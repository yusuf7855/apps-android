#!/usr/bin/env python3
"""Google Play pre-submission checks on a built app bundle (.aab).

    python3 tools/ci/play_check.py <app.aab> <app id>

Fails (exit 1) on things Play rejects or that need a declaration we have
not made:
  * target SDK below Play's current minimum for new apps;
  * a debuggable build;
  * 64-bit native libraries not aligned for 16 KB memory pages;
  * permissions Play restricts (exact-alarm "use", background location,
    SMS/call log, all-packages query, install packages, typed foreground
    services, …);
  * the advertising ID in a kids app (factory.json "ads": false), which
    the Families policy forbids.

The bundle's manifest is in aapt2's protobuf format; the few values read
here are found by their attribute names, without a protobuf library.
"""
import json
import re
import struct
import sys
import zipfile

# Play's target API requirement for new apps and updates (raise yearly).
MIN_TARGET_SDK = 35

RESTRICTED = {
    'USE_EXACT_ALARM': 'only for alarm-clock/calendar apps (use SCHEDULE_EXACT_ALARM)',
    'ACCESS_BACKGROUND_LOCATION': 'needs a Play declaration and video',
    'ACCESS_FINE_LOCATION': 'not declared: set "location": {"precise": true} in factory.json',
    'QUERY_ALL_PACKAGES': 'restricted by Play',
    'REQUEST_INSTALL_PACKAGES': 'restricted by Play',
    'MANAGE_EXTERNAL_STORAGE': 'restricted by Play',
    'READ_SMS': 'restricted by Play', 'SEND_SMS': 'restricted by Play',
    'RECEIVE_SMS': 'restricted by Play', 'READ_CALL_LOG': 'restricted by Play',
    'READ_CONTACTS': 'not used by any app',
    'RECORD_AUDIO': 'not used by any app', 'CAMERA': 'not used by any app',
    'READ_MEDIA_IMAGES': 'needs a Play declaration',
    'READ_MEDIA_VIDEO': 'needs a Play declaration',
    'SYSTEM_ALERT_WINDOW': 'not used by any app',
}
KIDS_FORBIDDEN = {
    'AD_ID': 'Families policy: no advertising ID in apps for children',
    'ACCESS_ADSERVICES_AD_ID': 'Families policy',
    'ACCESS_ADSERVICES_ATTRIBUTION': 'Families policy',
    'ACCESS_ADSERVICES_TOPICS': 'Families policy',
    'ACCESS_FINE_LOCATION': 'Families policy', 'ACCESS_COARSE_LOCATION': 'Families policy',
}


def attr_string(manifest: bytes, name: bytes):
    """Value of a string-valued attribute (proto field 3 after the name)."""
    i = manifest.find(name)
    if i < 0:
        return None
    j = i + len(name)
    if j < len(manifest) and manifest[j] == 0x1A:
        n = manifest[j + 1]
        return manifest[j + 2:j + 2 + n].decode('utf-8', 'replace')
    return None


def check(aab: str, app: str):
    problems, notes = [], []
    factory = json.load(open(f'apps/{app}/factory.json', encoding='utf-8'))
    kids = factory.get('ads', True) is False
    location = factory.get('location')
    precise = isinstance(location, dict) and location.get('precise') is True
    with zipfile.ZipFile(aab) as z:
        manifest = z.read('base/manifest/AndroidManifest.xml')
        libs = {n: z.read(n) for n in z.namelist()
                if n.startswith('base/lib/') and n.endswith('.so')}

    target = attr_string(manifest, b'targetSdkVersion')
    if target is None or not target.isdigit():
        problems.append('targetSdkVersion not found')
    elif int(target) < MIN_TARGET_SDK:
        problems.append(f'targetSdkVersion {target} < {MIN_TARGET_SDK} (Play minimum)')
    notes.append(f'targetSdk {target}, minSdk {attr_string(manifest, b"minSdkVersion")}, '
                 f'version {attr_string(manifest, b"versionName")} ({attr_string(manifest, b"versionCode")})')
    if b'debuggable' in manifest:
        problems.append('android:debuggable is set')

    perms = sorted({m.decode().split('.')[-1] for m in re.findall(
        rb'(?:android|com\.google\.android\.gms)[a-z.]*\.permission\.[A-Z_0-9]+', manifest)})
    notes.append('permissions: ' + ' '.join(perms))
    for p in perms:
        if p == 'ACCESS_FINE_LOCATION' and precise and not kids:
            pass  # foreground GPS for an offline phone; no Play declaration needed
        elif p in RESTRICTED:
            problems.append(f'permission {p}: {RESTRICTED[p]}')
        if p.startswith('FOREGROUND_SERVICE_'):
            problems.append(f'permission {p}: typed foreground service needs a Play declaration')
        if kids and p in KIDS_FORBIDDEN:
            problems.append(f'permission {p} in a kids app: {KIDS_FORBIDDEN[p]}')
    if re.search(rb'foregroundServiceType', manifest):
        problems.append('a service declares android:foregroundServiceType (Play declaration needed)')

    for name, data in sorted(libs.items()):
        if data[4] != 2:  # 32-bit: no 16 KB requirement
            continue
        e = '<' if data[5] == 1 else '>'
        phoff = struct.unpack(e + 'Q', data[0x20:0x28])[0]
        size, count = struct.unpack(e + 'HH', data[0x36:0x3A])
        for k in range(count):
            o = phoff + k * size
            if struct.unpack(e + 'I', data[o:o + 4])[0] == 1:  # PT_LOAD
                align = struct.unpack(e + 'Q', data[o + 48:o + 56])[0]
                if align < 0x4000:
                    problems.append(f'{name}: LOAD segment aligned to {align:#x} (< 16 KB)')
                    break
    notes.append(f'{sum(1 for d in libs.values() if d[4] == 2)} 64-bit native libraries checked for 16 KB pages')
    return problems, notes


if __name__ == '__main__':
    problems, notes = check(sys.argv[1], sys.argv[2])
    for n in notes:
        print(n)
    for p in problems:
        print(f'::error::{sys.argv[2]}: {p}')
    if problems:
        sys.exit(1)
    print(f'{sys.argv[2]}: Play checks passed')
