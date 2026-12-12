/// Load state shared by every content section.
sealed class ContentState<T> {
  const ContentState();
}

final class ContentLoading<T> extends ContentState<T> {
  const ContentLoading();
}

final class ContentLoaded<T> extends ContentState<T> {
  const ContentLoaded(this.data);

  final T data;
}

final class ContentFailed<T> extends ContentState<T> {
  const ContentFailed(this.error);

  final Object error;
}
