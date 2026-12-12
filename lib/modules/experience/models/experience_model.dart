import 'package:portfolio/core/data/json_reader.dart';

class ExperienceResponse {
  const ExperienceResponse({required this.experiences});

  factory ExperienceResponse.fromJson(Json json) => ExperienceResponse(
        experiences: readList(json, 'experiences', ExperienceItem.fromJson)
          ..sort((a, b) => a.index.compareTo(b.index)),
      );

  /// Newest first.
  final List<ExperienceItem> experiences;

  /// Year of the earliest role, for the "2017 – now" eyebrow.
  String get firstYear {
    if (experiences.isEmpty) return '';
    final from = experiences.last.fromDate;
    return from.length >= 4 ? from.substring(from.length - 4) : from;
  }
}

class ExperienceItem {
  const ExperienceItem({
    required this.index,
    required this.designation,
    required this.name,
    required this.location,
    required this.fromDate,
    required this.toDate,
    required this.summary,
    required this.tags,
  });

  factory ExperienceItem.fromJson(Json json) => ExperienceItem(
        index: readInt(json, 'index'),
        designation: readString(json, 'designation'),
        name: readString(json, 'name'),
        location: readString(json, 'location'),
        fromDate: readString(json, 'fromDate'),
        toDate: readString(json, 'toDate'),
        summary: readString(json, 'summary'),
        tags: readStrings(json, 'tags'),
      );

  final int index;
  final String designation;

  /// Company name.
  final String name;
  final String location;
  final String fromDate;
  final String toDate;
  final String summary;
  final List<String> tags;
}
