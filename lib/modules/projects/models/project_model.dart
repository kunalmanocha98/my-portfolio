import 'package:portfolio/core/data/json_reader.dart';
import 'package:portfolio/core/data/metric.dart';

class ProjectsResponse {
  const ProjectsResponse({required this.projects});

  factory ProjectsResponse.fromJson(Json json) => ProjectsResponse(
        projects: readList(json, 'projects', ProjectItem.fromJson)
          ..sort((a, b) => a.index.compareTo(b.index)),
      );

  final List<ProjectItem> projects;
}

/// One case study.
class ProjectItem {
  const ProjectItem({
    required this.index,
    required this.mono,
    required this.name,
    required this.shortName,
    required this.short,
    required this.subtitle,
    required this.category,
    required this.roleLine,
    required this.summary,
    required this.metrics,
    required this.diagram,
    required this.tags,
    required this.links,
    this.sourceNote,
  });

  factory ProjectItem.fromJson(Json json) {
    final name = readString(json, 'name');
    return ProjectItem(
      index: readInt(json, 'index'),
      mono: readString(json, 'mono'),
      name: name,
      shortName: readOptionalString(json, 'shortName') ?? name,
      short: readString(json, 'short'),
      subtitle: readString(json, 'subtitle'),
      category: readString(json, 'category'),
      roleLine: readString(json, 'roleLine'),
      summary: readString(json, 'summary'),
      metrics: readList(json, 'metrics', Metric.fromJson),
      diagram: ProjectDiagram.fromJson(readMap(json, 'diagram')),
      tags: readStrings(json, 'tags'),
      links: readList(json, 'links', Links.fromJson),
      sourceNote: readOptionalString(json, 'sourceNote'),
    );
  }

  final int index;

  /// Two-letter monogram for the device demo's list.
  final String mono;
  final String name;

  /// Name where space is tight (the device demo).
  final String shortName;

  /// One-line description in the device demo.
  final String short;

  /// Line under the name in the project list.
  final String subtitle;
  final String category;
  final String roleLine;
  final String summary;
  final List<Metric> metrics;
  final ProjectDiagram diagram;
  final List<String> tags;
  final List<Links> links;
  final String? sourceNote;
}

enum DiagramKind {
  /// Every node talks to the next, both ways: A ⇄ B ⇄ C.
  chain,

  /// The first node leads to all the others: A → B C D.
  fan,
}

class ProjectDiagram {
  const ProjectDiagram(
      {required this.title, required this.kind, required this.nodes});

  factory ProjectDiagram.fromJson(Json json) => ProjectDiagram(
        title: readString(json, 'title'),
        kind: readString(json, 'kind') == 'fan'
            ? DiagramKind.fan
            : DiagramKind.chain,
        nodes: readList(json, 'nodes', DiagramNode.fromJson),
      );

  final String title;
  final DiagramKind kind;
  final List<DiagramNode> nodes;
}

class DiagramNode {
  const DiagramNode(
      {required this.title, this.subtitle, this.highlighted = false});

  factory DiagramNode.fromJson(Json json) => DiagramNode(
        title: readString(json, 'title'),
        subtitle: readOptionalString(json, 'subtitle'),
        highlighted: readBool(json, 'highlighted'),
      );

  final String title;
  final String? subtitle;
  final bool highlighted;
}

class Links {
  const Links({required this.type, required this.label, required this.link});

  factory Links.fromJson(Json json) => Links(
        type: readString(json, 'type'),
        label: readString(json, 'label'),
        link: readString(json, 'link'),
      );

  /// android, ios or web.
  final String type;
  final String label;
  final String link;
}
