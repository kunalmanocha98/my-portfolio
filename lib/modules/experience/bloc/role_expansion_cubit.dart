import 'package:flutter_bloc/flutter_bloc.dart';

/// Which experience rows are open, by role `index`. Shared by the accordion
/// and the capability cards' "See role" links.
class RoleExpansionCubit extends Cubit<Set<int>> {
  RoleExpansionCubit() : super(const {0});

  void toggle(int index) => emit(state.contains(index)
      ? (Set.of(state)..remove(index))
      : {...state, index});

  void expand(int index) => emit({...state, index});

  void expandAll(Iterable<int> indexes) => emit(indexes.toSet());

  void collapseAll() => emit(const {});
}
