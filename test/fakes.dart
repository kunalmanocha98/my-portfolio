import 'dart:convert';
import 'dart:io';

import 'package:portfolio/app.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/modules/contact/model/contact_model.dart';
import 'package:portfolio/modules/education/model/education_model.dart';
import 'package:portfolio/modules/experience/models/experience_model.dart';
import 'package:portfolio/modules/personal/model/personal_detail_model.dart';
import 'package:portfolio/modules/projects/models/project_model.dart';
import 'package:portfolio/modules/techStack/model/tech_stack_model.dart';

/// The seed content, i.e. exactly what Firestore will hold.
final Map<String, dynamic> seed =
    jsonDecode(File('tool/seed/content.json').readAsStringSync())
        as Map<String, dynamic>;

Map<String, dynamic> doc(String path) => seed[path] as Map<String, dynamic>;

class FakeRepository<T> implements ContentRepository<T> {
  FakeRepository(this._fetch);

  FakeRepository.value(T value) : _fetch = (() async => value);

  final Future<T> Function() _fetch;
  int calls = 0;

  @override
  Future<T> fetch() {
    calls++;
    return _fetch();
  }
}

ContentRepositories seededRepositories() => ContentRepositories(
      personal: FakeRepository.value(
          PersonalDetailsResponse.fromJson(doc('Profile/Personal'))),
      techStack: FakeRepository.value(
          TechStackResponse.fromJson(doc('TechStack/techStack'))),
      projects: FakeRepository.value(
          ProjectsResponse.fromJson(doc('Projects/companyProjects'))),
      experience: FakeRepository.value(
          ExperienceResponse.fromJson(doc('Experience/relevantExperience'))),
      education: FakeRepository.value(
          EducationalResponse.fromJson(doc('Education/educationalDetails'))),
      contact: FakeRepository.value(
          ContactResponse.fromJson(doc('Profile/Contact'))),
    );
