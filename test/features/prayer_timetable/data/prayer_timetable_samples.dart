// Trimmed copies of real UmmahAPI answers (the envelope's `data`).

Map<String, dynamic> prayerTimesJson() => {
  'date': '2026-11-28',
  'timezone': 'Africa/Cairo',
  'location': {
    'latitude': 30.04,
    'longitude': 31.24,
    'city': {'name': 'Cairo', 'country_code': 'EG', 'distance_km': 3.2},
  },
  'calculation_method': 'Egyptian',
  'madhab': 'Shafi',
  'high_latitude_rule': 'MiddleOfTheNight (default)',
  'prayer_times': {
    'imsak': '04:49',
    'fajr': '04:59',
    'sunrise': '06:31',
    'dhuhr': '11:44',
    'asr': '14:35',
    'maghrib': '16:55',
    'isha': '18:17',
  },
  'prayer_datetimes': {
    'imsak': '2026-11-28T04:49:00+02:00',
    'fajr': '2026-11-28T04:59:00+02:00',
    'sunrise': '2026-11-28T06:31:00+02:00',
    'dhuhr': '2026-11-28T11:44:00+02:00',
    'asr': '2026-11-28T14:35:00+02:00',
    'maghrib': '2026-11-28T16:55:00+02:00',
    'isha': '2026-11-28T18:17:00+02:00',
  },
  'current_status': {
    'current_prayer': 'none',
    'next_prayer': 'fajr',
    'time_until_next': '4 hours',
    'minutes_until_next': 232,
  },
};

Map<String, dynamic> prayerMonthJson() => {
  'location': {'latitude': 30.04, 'longitude': 31.24},
  'timezone': 'Africa/Cairo',
  'month': 11,
  'year': 2026,
  'month_name': 'November',
  'calculation_method': 'Egyptian',
  'madhab': 'Shafi',
  'total_days': 2,
  'days': [
    {
      'date': '2026-11-01',
      'day': 1,
      'day_name': 'Sunday',
      'prayer_times': {
        'imsak': '04:31',
        'fajr': '04:41',
        'sunrise': '06:09',
        'dhuhr': '11:40',
        'asr': '14:45',
        'maghrib': '17:08',
        'isha': '18:27',
      },
      'prayer_datetimes': {'fajr': '2026-11-01T04:41:00+02:00'},
    },
    {
      'date': '2026-11-02',
      'day': 2,
      'day_name': 'Monday',
      'prayer_times': {
        'imsak': '04:31',
        'fajr': '04:41',
        'sunrise': '06:10',
        'dhuhr': '11:40',
        'asr': '14:44',
        'maghrib': '17:07',
        'isha': '18:26',
      },
      'prayer_datetimes': {'fajr': '2026-11-02T04:41:00+02:00'},
    },
  ],
};

Map<String, dynamic> ramadanJson() => {
  'location': {'latitude': 30.04, 'longitude': 31.24},
  'timezone': 'Africa/Cairo',
  'year': 2027,
  'hijri_year': 1448,
  'calendar': 'Umm al-Qura',
  'ramadans_in_year': [
    {'hijri_year': 1448, 'ramadan_start': '2027-02-08'},
  ],
  'ramadan_days': 29,
  'ramadan_start': '2027-02-08',
  'ramadan_end': '2027-03-08',
  'total_days': 3,
  'days': [
    {
      'day': 1,
      'date': '2027-02-08',
      'day_name': 'Monday',
      'hijri_date': '1 Ramadan 1448',
      'third': 'First Third (Mercy)',
      'suhoor_ends': '05:13',
      'fajr': '05:13',
      'sunrise': '06:41',
      'dhuhr': '12:10',
      'asr': '15:15',
      'iftar': '17:38',
      'maghrib': '17:38',
      'isha': '18:57',
    },
    {
      'day': 11,
      'date': '2027-02-18',
      'day_name': 'Thursday',
      'hijri_date': '11 Ramadan 1448',
      'third': 'Second Third (Forgiveness)',
      'suhoor_ends': '05:05',
      'fajr': '05:05',
      'sunrise': '06:32',
      'dhuhr': '12:10',
      'asr': '15:22',
      'iftar': '17:46',
      'maghrib': '17:46',
      'isha': '19:04',
    },
    {
      'day': 29,
      'date': '2027-03-08',
      'day_name': 'Monday',
      'hijri_date': '29 Ramadan 1448',
      'third': 'Last Third (Salvation from Fire)',
      'suhoor_ends': '04:47',
      'fajr': '04:47',
      'sunrise': '06:14',
      'dhuhr': '12:07',
      'asr': '15:28',
      'iftar': '17:59',
      'maghrib': '17:59',
      'isha': '19:16',
    },
  ],
};

Map<String, dynamic> qiblaJson() => {
  'qibla_direction': 136.1,
  'compass_bearing': 'SE',
  'location': {'latitude': 30.04, 'longitude': 31.24},
  'kaaba_coordinates': {'latitude': 21.4225, 'longitude': 39.8262},
  'distance_km': 1287.24,
  'distance_miles': 799.86,
  'note':
      'Bearing is calculated as true north (geographic north), not magnetic '
      'north.',
};

Map<String, dynamic> prayerTimesMethodsJson() => {
  'default_method': 'MuslimWorldLeague',
  'default_madhab': 'Shafi',
  'methods': [
    {
      'key': 'Egyptian',
      'name': 'Egyptian General Authority of Survey',
      'description': 'Used in Egypt and some Middle Eastern countries',
      'fajr_angle': '19.5°',
      'isha_angle': '17.5°',
      'aliases': ['egypt'],
    },
    {
      'key': 'UmmAlQura',
      'name': 'Umm Al-Qura University, Makkah',
      'description': 'Used in Saudi Arabia',
      'fajr_angle': '18.5°',
      'aliases': ['makkah', 'mecca'],
    },
    {
      'key': 'Hanafi',
      'name': 'Hanafi Madhab',
      'description': 'Asr when shadow = 2x object length',
      'fajr_angle': '18°',
      'isha_angle': '17°',
      'asr_calculation': 'Shadow length = 2x object length',
      'madhab': 'Hanafi',
      'aliases': [],
    },
  ],
  'madhabs': ['Shafi', 'Hanafi'],
  'high_latitude_rules': {
    'default': 'MiddleOfTheNight (adhan default)',
    'options': ['recommended', 'MiddleOfNight', 'SeventhOfNight', 'TwilightAngle'],
    'note': 'Locations above ~48° latitude can show extreme Fajr/Isha in summer.',
  },
};

Map<String, dynamic> prayerMethodsJson() => {
  'methods': {
    'UmmAlQura': {
      'name': 'Umm Al-Qura University, Makkah',
      'description': 'Used in Saudi Arabia',
      'fajr_angle': '18.5°',
      'isha_description': '90 minutes after Maghrib (120 minutes during Ramadan)',
    },
    'Shafi': {
      'name': 'Shafi Madhab',
      'description': 'Asr when shadow = 1x object length',
      'asr_calculation': 'Shadow length = 1x object length',
    },
    'Gulf': {
      'name': 'Gulf Region',
      'description': 'Used in Bahrain, Oman, Yemen',
      'fajr_angle': '19.5°',
      'isha_description': '90 minutes after Maghrib',
    },
  },
  'default_method': 'MuslimWorldLeague',
};
