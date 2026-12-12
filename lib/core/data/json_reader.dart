/// Lenient readers for Firestore maps: a missing or mistyped field becomes an
/// empty value instead of a crash.
typedef Json = Map<String, dynamic>;

String readString(Json json, String key) =>
    json[key] is String ? json[key] as String : '';

String? readOptionalString(Json json, String key) =>
    json[key] is String && (json[key] as String).isNotEmpty
        ? json[key] as String
        : null;

int readInt(Json json, String key) =>
    json[key] is num ? (json[key] as num).toInt() : 0;

bool readBool(Json json, String key) => json[key] == true;

List<String> readStrings(Json json, String key) => json[key] is List
    ? (json[key] as List).whereType<String>().toList()
    : const [];

/// Always returns a growable list, so callers can sort it.
List<T> readList<T>(Json json, String key, T Function(Json item) parse) =>
    json[key] is List
        ? (json[key] as List)
            .whereType<Map>()
            .map((m) => parse(Json.from(m)))
            .toList()
        : <T>[];

Json readMap(Json json, String key) =>
    json[key] is Map ? Json.from(json[key] as Map) : const {};
