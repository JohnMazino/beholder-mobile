Map<String, dynamic> asMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map((key, item) => MapEntry(key.toString(), item));
  }
  return const <String, dynamic>{};
}

List<dynamic> asList(dynamic value) {
  return value is List ? value : const <dynamic>[];
}

String asString(dynamic value, [String fallback = '']) {
  return value is String ? value : fallback;
}

String? asStringOrNull(dynamic value) {
  if (value is String && value.isNotEmpty) {
    return value;
  }
  return null;
}

int asInt(dynamic value, [int fallback = 0]) {
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value) ?? fallback;
  }
  return fallback;
}

double asDouble(dynamic value, [double fallback = 0]) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value) ?? fallback;
  }
  return fallback;
}

double? asDoubleOrNull(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value);
  }
  return null;
}

bool asBool(dynamic value, [bool fallback = false]) {
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value != 0;
  }
  if (value is String) {
    return value.toLowerCase() == 'true' || value == '1';
  }
  return fallback;
}

DateTime parseTimestamp(dynamic value) {
  if (value is DateTime) {
    return value.toUtc();
  }
  if (value is! String || value.isEmpty) {
    return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }

  // Go marshals time.Time with up to 9 fractional digits. Dart accepts at
  // most 6, so truncate the fraction before parsing.
  final normalized = value.replaceFirstMapped(RegExp(r'\.(\d+)'), (match) {
    final digits = match.group(1)!;
    final fraction = digits.padRight(6, '0').substring(0, 6);
    return '.$fraction';
  });

  return DateTime.tryParse(normalized)?.toUtc() ??
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}
