abstract class HouseholdConfig {
  /// Basis points: 10000 = 100 %.
  static const ratioScale = 10000;

  /// 50/50 until set in onboarding.
  static const defaultRatioA = 5000;

  /// Ratio presets offered in onboarding and settings (person A's share).
  static const ratioPresets = [5000, 6000, 6500, 7000];

  /// Step of the custom ratio slider (5 %).
  static const ratioStep = 500;

  static const onboardingSteps = 7;

  /// The most people in one household (A and B settle, the rest only share). Same as `HouseholdEndpoint.maxMembers`.
  static const maxMembers = 8;

  /// Shared preferences key (+ auth user id) of a space created during onboarding whose household is not written yet.
  static const pendingSpaceKey = "onboarding.pendingSpace.";
}
