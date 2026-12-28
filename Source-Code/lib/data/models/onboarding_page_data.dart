import 'package:material_ui/material_ui.dart';

@immutable
class OnboardingPageData {
  const OnboardingPageData({
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String badge;
  final String title;
  final String description;
  final IconData icon;
}
