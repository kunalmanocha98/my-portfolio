import 'package:portfolio/core/state/content_cubit.dart';
import 'package:portfolio/modules/personal/model/personal_detail_model.dart';

class PersonalBloc extends ContentCubit<PersonalDetailsResponse> {
  PersonalBloc(super.repository);
}
