import 'package:portfolio/core/state/content_cubit.dart';
import 'package:portfolio/modules/projects/models/project_model.dart';

class ProjectBloc extends ContentCubit<ProjectsResponse> {
  ProjectBloc(super.repository);
}
