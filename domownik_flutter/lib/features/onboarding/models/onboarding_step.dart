/// The onboarding steps, in order. [join] replaces [household] for someone with a code and skips the rest.
enum OnboardingStep {
  household,
  join,
  invite,
  calendars,
  cookidoo,
  apartment,
  mailbox,
  ratio;

  /// The position on the progress dots; [household] and [join] share the first one.
  int get position => switch (this) {
    household || join => 0,
    _ => index - invite.index + 1,
  };

  /// Where "back" leads. The household exists once [invite] shows, so there's no way back to creating it from there.
  OnboardingStep? get previous => switch (this) {
    household || invite => null,
    _ => values[index - 1],
  };
}
