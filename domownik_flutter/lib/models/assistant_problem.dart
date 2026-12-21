/// Why the assistant on the server gave no answer.
enum AssistantProblem {
  offline,

  /// The server has no Gemini key, or it is older than the app.
  notConfigured,

  /// Too many questions today.
  limit,
  failed,
}
