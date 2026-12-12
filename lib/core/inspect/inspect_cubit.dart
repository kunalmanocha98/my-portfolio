import 'package:flutter_bloc/flutter_bloc.dart';

/// Whether Inspect mode is on: each section is outlined and labelled with the
/// Flutter widget that builds it.
class InspectCubit extends Cubit<bool> {
  InspectCubit() : super(false);

  void toggle() => emit(!state);
}
