/// The on-device assistant (Gemma, through `core/local_ai.dart`) that checks what the photo readers found.
abstract class AiConfig {
  /// Context window of the model: prompt, photo and answer together. The photo takes about 280 tokens; the packing
  /// rules sent to the rules assistant are the longest prompt.
  static const contextTokens = 6144;

  /// Longest answer; the review answers are short JSON objects, a recipe or a list of rule changes the longest.
  static const maxAnswerTokens = 1024;

  /// A prompt (the photo's text, the packing rules) is cut to this many characters, so it stays in the context.
  static const maxTextChars = 9000;

  /// A review that takes longer is dropped: the form keeps what the rules found.
  static const answerTimeout = Duration(seconds: 90);

  /// The model (2-3 GB of memory) is released this long after its last answer.
  static const releaseAfter = Duration(minutes: 2);

  /// Two texts this similar (0-1, edit distance over length) are the same thing written a little differently: the
  /// assistant's version counts as a correction, not as another answer.
  static const closeTextSimilarity = 0.75;

  /// The model's size is shown in gigabytes of this many bytes.
  static const bytesPerGigabyte = 1000 * 1000 * 1000;
}
