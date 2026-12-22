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

  /// How long joining waits for the household to show up in the local database before reporting an error (the code can
  /// be entered again: joining twice is safe).
  static const joinReadyTimeout = Duration(seconds: 20);

  /// How long joining waits for the background sync to bring the joined household. A stuck sync ends in an error
  /// message instead of a button that stays disabled (joining again is safe).
  static const joinSyncTimeout = Duration(seconds: 30);

  /// How long leaving waits for the household to disappear from this phone. The server has let the person go by then,
  /// so a slow sync only means the screen changes a moment later.
  static const leaveSyncTimeout = Duration(seconds: 20);
}
