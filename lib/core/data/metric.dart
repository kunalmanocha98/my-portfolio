import 'package:portfolio/core/data/json_reader.dart';

/// A headline number with its caption, e.g. "1M+" / "Google Play downloads".
class Metric {
  const Metric({required this.value, required this.label});

  factory Metric.fromJson(Json json) => Metric(
      value: readString(json, 'value'), label: readString(json, 'label'));

  final String value;
  final String label;
}
