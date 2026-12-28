import 'package:material_ui/material_ui.dart';

@immutable
class AppSettings {
  const AppSettings({
    this.languageCode = 'en',
    this.textScaleFactor = 1.0,
    this.highContrast = false,
    this.reducedMotion = false,
  });

  final String languageCode;
  final double textScaleFactor;
  final bool highContrast;
  final bool reducedMotion;

  Locale get locale => Locale(languageCode == 'ta' ? 'ta' : 'en');

  AppSettings copyWith({
    String? languageCode,
    double? textScaleFactor,
    bool? highContrast,
    bool? reducedMotion,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      textScaleFactor: textScaleFactor ?? this.textScaleFactor,
      highContrast: highContrast ?? this.highContrast,
      reducedMotion: reducedMotion ?? this.reducedMotion,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'languageCode': languageCode,
      'textScaleFactor': textScaleFactor,
      'highContrast': highContrast,
      'reducedMotion': reducedMotion,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final code = json['languageCode'] as String? ?? 'en';
    final scale = (json['textScaleFactor'] as num?)?.toDouble() ?? 1.0;
    return AppSettings(
      languageCode: code == 'ta' ? 'ta' : 'en',
      textScaleFactor: scale.clamp(0.85, 1.5),
      highContrast: json['highContrast'] as bool? ?? false,
      reducedMotion: json['reducedMotion'] as bool? ?? false,
    );
  }
}
