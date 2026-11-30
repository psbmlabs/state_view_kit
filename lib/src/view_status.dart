/// The state a screen can be in.
enum ViewStatus { loading, success, empty, error, offline }

/// How the loading state is drawn by default.
enum LoadingStyle {
  /// Shimmer skeleton placeholder.
  shimmer,

  /// Centered custom loader (liquid / Lottie / SVG / image / widget).
  loader,
}
