class AppConstants {
  // Prayer API
  static const prayerApiBase = 'https://api.aladhan.com/v1';
  static const hadithApiBase =
      'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1';

  // Default location (Dhaka, Bangladesh)
  static const defaultCity = 'Dhaka';
  static const defaultCountry = 'Bangladesh';
  static const defaultMethod = 1; // University of Islamic Sciences, Karachi

  // Notification
  static const defaultOffsetMinutes = 10;

  // Storage keys
  static const keyUser = 'user';
  static const keyGroups = 'groups';
  static const keyPrayerTimes = 'prayer_times';
  static const keyLastPrayerFetch = 'last_prayer_fetch';
  static const keyNotificationOffset = 'notification_offset';
  static const keyAdhanVolume = 'adhan_volume_percent';
  static const keyOnboarded = 'onboarded';

  /// Personal (per device) on/off for each prayer's adhan notification.
  /// Not stored in the group — every member decides for themselves.
  static String prayerEnabledKey(String namazName) =>
      'prayer_notif_enabled_$namazName';
  static const keyFcmToken = 'fcm_token';

  // Namaz names
  static const namazNames = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

  // Notification channels
  static const namazChannelId = 'namaz_adhan_channel_v10';
  static const namazChannelName = 'Namaz Adhan Alerts';
  static const hadithChannelId = 'hadith_channel_v6';
  static const hadithChannelName = 'Hadith Notifications';
}
