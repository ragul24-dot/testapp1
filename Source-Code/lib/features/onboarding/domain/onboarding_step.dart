import 'package:material_ui/material_ui.dart';

/// Visual tone for an onboarding step illustration card.
enum OnboardingTone { lost, found, community, updates }

/// Data describing one slide in the Findora onboarding walkthrough.
@immutable
class OnboardingStep {
  const OnboardingStep({
    required this.stepLabel,
    required this.title,
    required this.description,
    required this.icon,
    required this.highlights,
    required this.tone,
  });

  final String stepLabel;
  final String title;
  final String description;
  final IconData icon;
  final List<String> highlights;
  final OnboardingTone tone;
}
