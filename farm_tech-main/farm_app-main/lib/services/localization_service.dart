import 'package:shared_preferences/shared_preferences.dart';

class LocalizationService {
  static const String _languageKey = 'selected_language';
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> setLanguage(String languageCode) async {
    await _prefs?.setString(_languageKey, languageCode);
  }

  static String getLanguage() {
    return _prefs?.getString(_languageKey) ?? 'en';
  }

  static bool get isTelugu => getLanguage() == 'te';
}

class Translations {
  static const Map<String, Map<String, String>> _translations = {
    'en': {
      'welcome_back': 'Welcome back',
      'ready_to_grow': 'Ready to grow your farm?',
      'good_morning': 'Good Morning!',
      'good_afternoon': 'Good Afternoon!',
      'good_evening': 'Good Evening!',
      'weather': 'Weather',
      'search_placeholder': 'Search crops, techniques, market prices...',
      'agricultural_techniques': 'Agricultural Techniques',
      'soil_test_report': 'Soil Test Report',
      'crop_recommendations': 'Crop Recommendations',
      'market_prices': 'Market Prices',
      'government_schemes': 'Government Schemes',
      'data_visualizations': 'Data Visualizations',
      'settings': 'Settings',
      'logout': 'Logout',
      'home': 'Home',
      'my_profile': 'My Profile',
      'help_support': 'Help & Support',
      'explore_features': 'Explore Features',
    },
    'te': {
      'welcome_back': 'తిరిగి స్వాగతం',
      'ready_to_grow': 'మీ వ్యవసాయాన్ని అభివృద్ధి పరచడానికి సిద్ధంగా ఉన్నారా?',
      'good_morning': 'శుభోదయం!',
      'good_afternoon': 'మధ్యాహ్న శుభాకాంక్షలు!',
      'good_evening': 'శుభ సాయంత్రం!',
      'weather': 'వాతావరణం',
      'search_placeholder': 'పంటలు, పద్ధతులు, మార్కెట్ ధరలను వెతకండి...',
      'agricultural_techniques': 'వ్యవసాయ పద్ధతులు',
      'soil_test_report': 'నేల పరీక్ష నివేదిక',
      'crop_recommendations': 'పంట సిఫార్సులు',
      'market_prices': 'మార్కెట్ ధరలు',
      'government_schemes': 'ప్రభుత్వ పథకాలు',
      'data_visualizations': 'డేటా దృశ్యీకరణలు',
      'settings': 'సెట్టింగ్‌లు',
      'logout': 'లాగ్ అవుట్',
      'home': 'హోం',
      'my_profile': 'నా ప్రొఫైల్',
      'help_support': 'సహాయం & మద్దతు',
      'explore_features': 'ఫీచర్లను అన్వేషించండి',
    },
  };

  static String get(String key) {
    final language = LocalizationService.getLanguage();
    return _translations[language]?[key] ?? _translations['en']?[key] ?? key;
  }
}
