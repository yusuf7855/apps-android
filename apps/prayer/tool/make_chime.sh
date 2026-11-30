#!/usr/bin/env bash
# Synthesizes the "soft chime" prayer notification sound (our own work, no
# third-party recording): a G5 → E5 "ding-dong" of sine partials with a soft
# attack and an exponential decay, 3 s with a fade-out.
#
#   bash tool/make_chime.sh            # from apps/prayer; needs ffmpeg
#
# Outputs (committed):
#   android/app/src/main/res/raw/chime.ogg   Android channel sound
#   assets/sounds/chime.caf                  iOS (copied to Library/Sounds
#                                            at startup, see sound_installer)
set -euo pipefail
cd "$(dirname "$0")/.."

note() { # frequency, start
  local f=$1 s=$2
  echo "gte(t,$s)*(1-exp(-(t-$s)*180))*exp(-(t-$s)*2.4)*(0.55*sin(2*PI*$f*(t-$s))+0.16*sin(2*PI*2*$f*(t-$s))+0.05*sin(2*PI*3*$f*(t-$s)))"
}
expr="0.9*($(note 783.99 0)+$(note 659.25 0.62))"

mkdir -p android/app/src/main/res/raw assets/sounds
ffmpeg -hide_banner -loglevel error -y -f lavfi \
  -i "aevalsrc='$expr':s=44100:d=3.0" \
  -af "afade=t=out:st=2.4:d=0.6" -ac 1 -c:a libvorbis -q:a 5 \
  android/app/src/main/res/raw/chime.ogg
ffmpeg -hide_banner -loglevel error -y -f lavfi \
  -i "aevalsrc='$expr':s=22050:d=3.0" \
  -af "afade=t=out:st=2.4:d=0.6" -ac 1 -c:a pcm_s16le \
  assets/sounds/chime.caf
ls -l android/app/src/main/res/raw/chime.ogg assets/sounds/chime.caf
