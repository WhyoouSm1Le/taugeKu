Map<String, dynamic> asStringMap(Object? value) {
  if (value is Map) {
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
  return <String, dynamic>{};
}

double? asDouble(Object? value) => value is num ? value.toDouble() : null;

int? asInt(Object? value) => value is num ? value.toInt() : null;

String asString(Object? value, {String fallback = ''}) {
  if (value is String && value.isNotEmpty) return value;
  return fallback;
}

DateTime? asDateTime(Object? millis) {
  if (millis is num) return DateTime.fromMillisecondsSinceEpoch(millis.toInt());
  return null;
}