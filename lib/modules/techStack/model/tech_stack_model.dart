import 'package:portfolio/core/data/json_reader.dart';
import 'package:portfolio/core/data/metric.dart';

/// Content of the "What I build" section: capability cards, the toolbox and
/// the marquee under the hero.
class TechStackResponse {
  const TechStackResponse({
    required this.list,
    required this.capabilities,
    required this.marquee,
  });

  factory TechStackResponse.fromJson(Json json) => TechStackResponse(
        list: readList(json, 'list', TechStackItem.fromJson),
        capabilities: readList(json, 'capabilities', Capability.fromJson),
        marquee: readStrings(json, 'marquee'),
      );

  final List<TechStackItem> list;
  final List<Capability> capabilities;
  final List<String> marquee;

  /// Toolbox categories in first-seen order.
  List<String> get categories =>
      list.map((item) => item.category).toSet().toList();
}

class TechStackItem {
  const TechStackItem({
    required this.name,
    required this.category,
    this.note,
    this.primary = false,
  });

  factory TechStackItem.fromJson(Json json) => TechStackItem(
        name: readString(json, 'name'),
        category: readString(json, 'category'),
        note: readOptionalString(json, 'note'),
        primary: readBool(json, 'primary'),
      );

  final String name;
  final String category;
  final String? note;

  /// The main tool, shown wider and in the accent colour.
  final bool primary;
}

class Capability {
  const Capability({
    required this.icon,
    required this.tags,
    required this.title,
    required this.description,
    required this.metrics,
    required this.where,
    required this.roleIndex,
    required this.featured,
  });

  factory Capability.fromJson(Json json) => Capability(
        icon: readString(json, 'icon'),
        tags: readString(json, 'tags'),
        title: readString(json, 'title'),
        description: readString(json, 'description'),
        metrics: readList(json, 'metrics', Metric.fromJson),
        where: readString(json, 'where'),
        roleIndex: readInt(json, 'roleIndex'),
        featured: readBool(json, 'featured'),
      );

  /// One of: phone, video, shield, cart, code.
  final String icon;
  final String tags;
  final String title;
  final String description;
  final List<Metric> metrics;
  final String where;

  /// `index` of the experience entry that "See role" opens.
  final int roleIndex;
  final bool featured;
}
