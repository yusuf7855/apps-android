import 'sound_installer_web.dart'
    if (dart.library.io) 'sound_installer_io.dart'
    as platform;

/// iOS plays custom notification sounds from the app bundle or from
/// Library/Sounds. Flutter assets live elsewhere, so the chime is copied
/// there once (no Xcode project change needed). Android plays it from
/// res/raw; the web has no notifications.
Future<void> installNotificationSounds() => platform.installSounds();
