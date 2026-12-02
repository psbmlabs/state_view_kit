/// The state a screen can be in.
enum ViewStatus { loading, success, empty, error, offline }

/// How the loading state is drawn by default.
enum LoadingStyle {
  /// Shimmer skeleton placeholder.
  shimmer,

  /// Centered custom loader (liquid / Lottie / SVG / image / widget).
  loader,
}

/// What the success state shows.
enum SuccessDisplay {
  /// Your `builder` content (default).
  content,

  /// Only the success message (icon / title / text), your content is not shown.
  /// Good for "order placed" or "saved" screens.
  message,

  /// The success message first, then your content after
  /// `successMessageDuration`.
  messageThenContent,
}
