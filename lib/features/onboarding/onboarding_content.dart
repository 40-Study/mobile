import 'package:study/features/onboarding/models/onboarding_page_data.dart';
import 'package:study/features/onboarding/widgets/onboarding_illustrations.dart';
import 'package:study/l10n/app_localizations.dart';

/// Danh sách 3 trang onboarding với custom illustrations.
List<OnboardingPageData> onboardingPages(AppLocalizations l10n) => [
  OnboardingPageData(
    title: l10n.onboardingPage1Title,
    subtitle: l10n.onboardingPage1Subtitle,
    highlightText: l10n.onboardingPage1Highlight,
    illustrationBuilder: (context, {required isActive}) =>
        AiCardIllustration(isActive: isActive),
  ),
  OnboardingPageData(
    title: l10n.onboardingPage2Title,
    subtitle: l10n.onboardingPage2Subtitle,
    highlightText: l10n.onboardingPage2Highlight,
    illustrationBuilder: (context, {required isActive}) =>
        CodeEditorIllustration(isActive: isActive),
  ),
  OnboardingPageData(
    title: l10n.onboardingPage3Title,
    subtitle: l10n.onboardingPage3Subtitle,
    highlightText: l10n.onboardingPage3Highlight,
    buttonLabel: l10n.onboardingStartLearning,
    illustrationBuilder: (context, {required isActive}) =>
        CommunityIllustration(isActive: isActive),
  ),
];
