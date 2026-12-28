import 'package:material_ui/material_ui.dart';

/// Lightweight bilingual localization table for English (`en`) and Tamil (`ta`).
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ta'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppLocalizationsScope>();
    if (scope != null) return scope.localizations;
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(Locale('en'));
  }

  bool get isTamil => locale.languageCode == 'ta';

  String _pick(String en, String ta) => isTamil ? ta : en;

  String get appName => _pick('Dropora', 'டிராப்போரா');
  String get navHome => _pick('Home', 'முகப்பு');
  String get navRelief => _pick('Relief', 'நிவாரணம்');
  String get navInventory => _pick('Inventory', 'கையிருப்பு');
  String get navUiKit => _pick('UI Kit', 'வடிவம்');
  String get navProfile => _pick('Profile', 'சுயவிவரம்');

  String welcomeGreeting(String name) =>
      isTamil ? 'வணக்கம், $name' : 'Welcome, $name';

  String get workspaceProgress =>
      _pick('Workspace progress', 'பணியிட முன்னேற்றம்');
  String get workspaceItems => _pick('Workspace items', 'பணியிட உருப்படிகள்');
  String get volunteerTeam => _pick('Volunteer team', 'தன்னார்வ குழு');
  String get deliveryTracking =>
      _pick('Delivery tracking', 'விநியோகக் கண்காணிப்பு');
  String get emergencyAndSafety =>
      _pick('Emergency & safety', 'அவசரத் தகவல் & பாதுகாப்பு');
  String get reportsAndAnalytics =>
      _pick('Reports & analytics', 'அறிக்கைகள் & பகுப்பாய்வு');
  String get offlineStorageSync =>
      _pick('Offline storage & sync', 'ஆஃப்லைன் சேமிப்பு & ஒத்திசைவு');
  String get languageAndAccessibility =>
      _pick('Language & accessibility', 'மொழி & அணுகல்தன்மை');

  String get settingsTitle =>
      _pick('Language & Accessibility', 'மொழி & அணுகல்தன்மை');
  String get languageSectionTitle => _pick('App language', 'செயலி மொழி');
  String get languageSectionSubtitle => _pick(
        'Switch between English and Tamil across Dropora',
        'ஆங்கிலம் மற்றும் தமிழ் மொழிகளுக்கு இடையில் மாற்றவும்',
      );
  String get englishLabel => 'English';
  String get tamilLabel => 'தமிழ் (Tamil)';
  String get previewCardTitle =>
      _pick('Live localized preview', 'நேரடி மொழி முன்னோட்டம்');
  String get previewCardBody => _pick(
        'Emergency relief requests, routes, and safety guides adapt to your chosen language and text size.',
        'அவசர நிவாரண கோரிக்கைகள், வழித்தடங்கள் மற்றும் பாதுகாப்பு வழிகாட்டிகள் உங்கள் மொழி மற்றும் எழுத்து அளவுக்கு ஏற்ப மாறும்.',
      );

  String get textSizeTitle => _pick('Text size', 'எழுத்து அளவு');
  String get textSizeSubtitle => _pick(
        'Increase font scaling for easier reading',
        'எளிதாக படிக்க எழுத்து அளவை பெரிதாக்கவும்',
      );
  String get textNormal => _pick('Default (100%)', 'இயல்பு (100%)');
  String get textLarge => _pick('Large (115%)', 'பெரியது (115%)');
  String get textExtraLarge => _pick('XL (130%)', 'மிகப் பெரியது (130%)');

  String get visualAccessTitle =>
      _pick('Visual & motion support', 'காட்சி & இயக்க உதவி');
  String get highContrastTitle => _pick('High contrast mode', 'உயர் மாறுபாடு');
  String get highContrastSubtitle => _pick(
        'Stronger borders and sharper text contrast',
        'தெளிவான எல்லைகள் மற்றும் கூர்மையான எழுத்து மாறுபாடு',
      );
  String get reducedMotionTitle => _pick('Reduce motion', 'இயக்கத்தைக் குறை');
  String get reducedMotionSubtitle => _pick(
        'Minimize animations for comfortable navigation',
        'மென்மையான பயன்பாட்டிற்காக அசைவூட்டங்களைக் குறைக்கவும்',
      );
  String get screenReaderTitle =>
      _pick('Screen reader & touch targets', 'திரை வாசிப்பான் & தொடு இலக்குகள்');
  String get screenReaderSubtitle => _pick(
        'All interactive controls maintain semantic labels and at least 48dp touch height.',
        'அனைத்து பொத்தான்களும் பொருள் லேபிள்கள் மற்றும் குறைந்தது 48dp தொடு அளவைக் கொண்டுள்ளன.',
      );
  String get resetDefaults => _pick('Reset defaults', 'இயல்புநிலைக்கு மீட்டமை');
}

class AppLocalizationsScope extends InheritedWidget {
  AppLocalizationsScope({
    super.key,
    required this.locale,
    required super.child,
  }) : localizations = AppLocalizations(locale);

  final Locale locale;
  final AppLocalizations localizations;

  @override
  bool updateShouldNotify(AppLocalizationsScope oldWidget) =>
      oldWidget.locale.languageCode != locale.languageCode;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales
          .any((supported) => supported.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
