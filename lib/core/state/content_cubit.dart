import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/core/state/content_state.dart';

/// Loads one section's content from its repository. Each section's cubit
/// extends this, so the loader and the sections share one state shape.
class ContentCubit<T> extends Cubit<ContentState<T>> {
  ContentCubit(this._repository) : super(ContentLoading<T>());

  final ContentRepository<T> _repository;

  Future<void> load() async {
    if (state is! ContentLoading<T>) emit(ContentLoading<T>());
    try {
      final data = await _repository.fetch();
      if (!isClosed) emit(ContentLoaded<T>(data));
    } catch (error, stackTrace) {
      if (isClosed) return;
      addError(error, stackTrace);
      emit(ContentFailed<T>(error));
    }
  }
}
