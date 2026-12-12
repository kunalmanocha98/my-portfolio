import 'package:portfolio/core/data/json_reader.dart';

class EducationalResponse {
  const EducationalResponse({required this.educationalDetails});

  factory EducationalResponse.fromJson(Json json) => EducationalResponse(
        educationalDetails:
            readList(json, 'educationDetails', EducationalDetails.fromJson)
              ..sort((a, b) => a.index.compareTo(b.index)),
      );

  final List<EducationalDetails> educationalDetails;
}

class EducationalDetails {
  const EducationalDetails({
    required this.index,
    required this.name,
    required this.institution,
    required this.location,
    required this.fromDate,
    required this.toDate,
    required this.summary,
  });

  factory EducationalDetails.fromJson(Json json) => EducationalDetails(
        index: readInt(json, 'index'),
        name: readString(json, 'name'),
        institution: readString(json, 'institution'),
        location: readString(json, 'location'),
        fromDate: readString(json, 'fromDate'),
        toDate: readString(json, 'toDate'),
        summary: readString(json, 'summary'),
      );

  final int index;

  /// Degree name.
  final String name;
  final String institution;
  final String location;
  final String fromDate;
  final String toDate;
  final String summary;
}
