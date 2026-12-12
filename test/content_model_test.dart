import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/modules/contact/model/contact_model.dart';
import 'package:portfolio/modules/education/model/education_model.dart';
import 'package:portfolio/modules/experience/models/experience_model.dart';
import 'package:portfolio/modules/personal/model/personal_detail_model.dart';
import 'package:portfolio/modules/projects/models/project_model.dart';
import 'package:portfolio/modules/techStack/model/tech_stack_model.dart';

import 'fakes.dart';

void main() {
  test('seed content parses into every model', () {
    final personal = PersonalDetailsResponse.fromJson(doc('Profile/Personal'));
    expect(personal.initials, 'KM');
    expect(personal.stats, hasLength(4));
    expect(personal.chat.replies, hasLength(5));
    expect(personal.currentRole.company, 'Rally OurBus');

    final tech = TechStackResponse.fromJson(doc('TechStack/techStack'));
    expect(tech.list, hasLength(15));
    expect(tech.categories, ['Mobile', 'Web', 'Backend', 'Tools']);
    expect(tech.list.where((t) => t.primary).single.name, 'Flutter');
    expect(tech.capabilities.where((c) => c.featured), hasLength(1));

    final projects =
        ProjectsResponse.fromJson(doc('Projects/companyProjects')).projects;
    expect(projects.map((p) => p.mono), ['RO', 'EF', 'CH', 'FO']);
    expect(projects[0].links, hasLength(4));
    expect(projects[1].shortName, 'Eureka Forbes');
    expect(projects[2].shortName, 'Canara HSBC Life');
    expect(projects[2].diagram.kind, DiagramKind.fan);
    expect(projects[3].roleLine, contains('Netree E-Services'));

    final roles =
        ExperienceResponse.fromJson(doc('Experience/relevantExperience'));
    expect(roles.experiences, hasLength(8));
    expect(roles.firstYear, '2017');

    // "See role" links point at roles that exist.
    final indexes = roles.experiences.map((e) => e.index).toSet();
    expect(
        tech.capabilities.every((c) => indexes.contains(c.roleIndex)), isTrue);

    expect(
        EducationalResponse.fromJson(doc('Education/educationalDetails'))
            .educationalDetails,
        hasLength(2));
    expect(ContactResponse.fromJson(doc('Profile/Contact')).socialLinks,
        hasLength(4));
  });

  test('missing or mistyped fields fall back instead of throwing', () {
    final p = PersonalDetailsResponse.fromJson({'name': 42, 'stats': 'x'});
    expect(p.name, '');
    expect(p.stats, isEmpty);
    expect(p.cv, isNull);
    expect(ProjectsResponse.fromJson({}).projects, isEmpty);
    expect(ExperienceResponse.fromJson({}).firstYear, '');
  });

  test('lists are sorted by index', () {
    final r = ExperienceResponse.fromJson({
      'experiences': [
        {'index': 2, 'name': 'c'},
        {'index': 0, 'name': 'a'},
        {'index': 1, 'name': 'b'},
      ]
    });
    expect(r.experiences.map((e) => e.name), ['a', 'b', 'c']);
  });
}
