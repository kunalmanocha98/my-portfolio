import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/core/data/firebase_paths.dart';
import 'package:portfolio/core/inspect/inspect_cubit.dart';
import 'package:portfolio/core/navigation/section_navigator.dart';
import 'package:portfolio/core/services/link_service.dart';
import 'package:portfolio/core/strings.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/modules/contact/bloc/contact_bloc.dart';
import 'package:portfolio/modules/contact/model/contact_model.dart';
import 'package:portfolio/modules/education/bloc/education_bloc.dart';
import 'package:portfolio/modules/education/model/education_model.dart';
import 'package:portfolio/modules/experience/bloc/exp_bloc.dart';
import 'package:portfolio/modules/experience/bloc/role_expansion_cubit.dart';
import 'package:portfolio/modules/experience/models/experience_model.dart';
import 'package:portfolio/modules/home/bloc/home_bloc.dart';
import 'package:portfolio/modules/home/home_page.dart';
import 'package:portfolio/modules/personal/bloc/device_preview_cubit.dart';
import 'package:portfolio/modules/personal/bloc/personal_bloc.dart';
import 'package:portfolio/modules/personal/model/personal_detail_model.dart';
import 'package:portfolio/modules/playground/bloc/playground_cubit.dart';
import 'package:portfolio/modules/projects/bloc/project_bloc.dart';
import 'package:portfolio/modules/projects/bloc/project_selection_cubit.dart';
import 'package:portfolio/modules/projects/models/project_model.dart';
import 'package:portfolio/modules/techStack/bloc/tech_bloc.dart';
import 'package:portfolio/modules/techStack/model/tech_stack_model.dart';
import 'package:portfolio/modules/theme/bloc/theme_bloc.dart';
import 'package:portfolio/modules/theme/state/theme_state.dart';

/// Where each section's content comes from.
class ContentRepositories {
  const ContentRepositories({
    required this.personal,
    required this.techStack,
    required this.projects,
    required this.experience,
    required this.education,
    required this.contact,
  });

  factory ContentRepositories.firestore(FirebaseFirestore db) =>
      ContentRepositories(
        personal: FirestoreContentRepository(
            db, FirebasePaths.personal, PersonalDetailsResponse.fromJson),
        techStack: FirestoreContentRepository(
            db, FirebasePaths.techStack, TechStackResponse.fromJson),
        projects: FirestoreContentRepository(
            db, FirebasePaths.projects, ProjectsResponse.fromJson),
        experience: FirestoreContentRepository(
            db, FirebasePaths.experience, ExperienceResponse.fromJson),
        education: FirestoreContentRepository(
            db, FirebasePaths.education, EducationalResponse.fromJson),
        contact: FirestoreContentRepository(
            db, FirebasePaths.contact, ContactResponse.fromJson),
      );

  final ContentRepository<PersonalDetailsResponse> personal;
  final ContentRepository<TechStackResponse> techStack;
  final ContentRepository<ProjectsResponse> projects;
  final ContentRepository<ExperienceResponse> experience;
  final ContentRepository<EducationalResponse> education;
  final ContentRepository<ContactResponse> contact;
}

/// Composition root: wires repositories into cubits and builds the app.
class PortfolioApp extends StatelessWidget {
  const PortfolioApp({
    super.key,
    required this.content,
    required this.links,
    this.fonts,
  });

  final ContentRepositories content;
  final LinkService links;

  /// Completes when the web fonts are in. Defaults to Google Fonts' pending
  /// downloads.
  final Future<void> Function()? fonts;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: links),
        RepositoryProvider(create: (_) => SectionNavigator()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeBloc()),
          BlocProvider(create: (_) => InspectCubit()),
          BlocProvider(create: (_) => PersonalBloc(content.personal)..load()),
          BlocProvider(create: (_) => TechBloc(content.techStack)..load()),
          BlocProvider(create: (_) => ProjectBloc(content.projects)..load()),
          BlocProvider(create: (_) => ExpBloc(content.experience)..load()),
          BlocProvider(create: (_) => EducationBloc(content.education)..load()),
          BlocProvider(create: (_) => ContactBloc(content.contact)..load()),
          BlocProvider(create: (_) => ProjectSelectionCubit()),
          BlocProvider(create: (_) => RoleExpansionCubit()),
          BlocProvider(create: (_) => DevicePreviewCubit()),
          BlocProvider(create: (_) => PlaygroundCubit()),
          BlocProvider(
            create: (context) => HomeBloc(
              {
                'Hero': context.read<PersonalBloc>(),
                'Capabilities': context.read<TechBloc>(),
                'Projects': context.read<ProjectBloc>(),
                'Experience': context.read<ExpBloc>(),
                'Education': context.read<EducationBloc>(),
                'Contact': context.read<ContactBloc>(),
              },
              fonts: (fonts ?? GoogleFonts.pendingFonts)(),
            ),
          ),
        ],
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, theme) => MaterialApp(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(Brightness.light, theme.seed),
            darkTheme: AppTheme.build(Brightness.dark, theme.seed),
            themeMode: theme.themeMode,
            themeAnimationDuration: const Duration(milliseconds: 350),
            home: const HomePage(),
          ),
        ),
      ),
    );
  }
}
