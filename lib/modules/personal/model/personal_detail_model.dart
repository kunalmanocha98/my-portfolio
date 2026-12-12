import 'package:portfolio/core/data/json_reader.dart';
import 'package:portfolio/core/data/metric.dart';

/// Hero content plus what the device demo shows.
class PersonalDetailsResponse {
  const PersonalDetailsResponse({
    required this.name,
    required this.title,
    required this.eyebrow,
    required this.headline,
    required this.headlineAccent,
    required this.description,
    required this.stats,
    required this.deviceStats,
    required this.currentRole,
    required this.platforms,
    required this.chat,
    this.cv,
  });

  factory PersonalDetailsResponse.fromJson(Json json) =>
      PersonalDetailsResponse(
        name: readString(json, 'name'),
        title: readString(json, 'title'),
        eyebrow: readString(json, 'eyebrow'),
        headline: readString(json, 'headline'),
        headlineAccent: readString(json, 'headlineAccent'),
        description: readString(json, 'description'),
        stats: readList(json, 'stats', Metric.fromJson),
        deviceStats: readList(json, 'deviceStats', Metric.fromJson),
        currentRole: CurrentRole.fromJson(readMap(json, 'currentRole')),
        platforms: readString(json, 'platforms'),
        chat: ChatScript.fromJson(readMap(json, 'chat')),
        cv: json['cv'] is Map ? Cv.fromJson(readMap(json, 'cv')) : null,
      );

  final String name;
  final String title;
  final String eyebrow;
  final String headline;
  final String headlineAccent;
  final String description;
  final List<Metric> stats;
  final List<Metric> deviceStats;
  final CurrentRole currentRole;
  final String platforms;
  final ChatScript chat;
  final Cv? cv;

  /// "KM" for "Kunal Manocha".
  String get initials => name
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
}

class Cv {
  const Cv({required this.cvPath, required this.cvName});

  factory Cv.fromJson(Json json) => Cv(
      cvPath: readString(json, 'cvPath'), cvName: readString(json, 'cvName'));

  final String cvPath;
  final String cvName;
}

class CurrentRole {
  const CurrentRole(
      {required this.company, required this.title, required this.since});

  factory CurrentRole.fromJson(Json json) => CurrentRole(
        company: readString(json, 'company'),
        title: readString(json, 'title'),
        since: readString(json, 'since'),
      );

  final String company;
  final String title;
  final String since;
}

/// The canned conversation in the device demo's Chat tab.
class ChatScript {
  const ChatScript({required this.intro, required this.replies});

  factory ChatScript.fromJson(Json json) => ChatScript(
        intro: readString(json, 'intro'),
        replies: readList(json, 'replies', ChatReply.fromJson),
      );

  final String intro;
  final List<ChatReply> replies;
}

class ChatReply {
  const ChatReply(
      {required this.id, required this.label, required this.answer});

  factory ChatReply.fromJson(Json json) => ChatReply(
        id: readString(json, 'id'),
        label: readString(json, 'label'),
        answer: readString(json, 'answer'),
      );

  final String id;
  final String label;
  final String answer;
}
