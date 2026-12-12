import 'package:flutter_bloc/flutter_bloc.dart';

/// Position of the open case study. Shared by the Projects section and the
/// device demo's Projects tab.
class ProjectSelectionCubit extends Cubit<int> {
  ProjectSelectionCubit() : super(0);

  void select(int position) => emit(position);
}
