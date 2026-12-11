import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/content_suggestion.dart';
import 'suggestion_repository.dart';

class PublishedContentSnapshot {
  const PublishedContentSnapshot({
    required this.savedAt,
    required this.records,
  });

  final DateTime savedAt;
  final List<PublishedContentRecord> records;
}

class PublishedContentCache {
  PublishedContentCache(this._preferences);

  static const _snapshotKey = 'published_content.snapshot.v1';

  final SharedPreferences _preferences;

  static Future<PublishedContentCache> load() async {
    return PublishedContentCache(await SharedPreferences.getInstance());
  }

  PublishedContentSnapshot? read() {
    final raw = _preferences.getString(_snapshotKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      final savedAtRaw = decoded['savedAt'];
      final recordsRaw = decoded['records'];
      if (savedAtRaw is! String || recordsRaw is! List) return null;
      final savedAt = DateTime.tryParse(savedAtRaw);
      if (savedAt == null) return null;
      final records = <PublishedContentRecord>[];
      for (final entry in recordsRaw) {
        if (entry is! Map) continue;
        final type = _moduleByName(entry['type']);
        final key = entry['key'];
        final payload = entry['payload'];
        if (type == null || key is! String || payload is! Map) continue;
        records.add(
          PublishedContentRecord(
            type: type,
            key: key,
            payload: Map<String, Object?>.from(payload),
          ),
        );
      }
      return PublishedContentSnapshot(savedAt: savedAt, records: records);
    } on FormatException {
      return null;
    }
  }

  Future<void> save(
    List<PublishedContentRecord> records,
    DateTime savedAt,
  ) async {
    await _preferences.setString(
      _snapshotKey,
      jsonEncode({
        'savedAt': savedAt.toIso8601String(),
        'records': [
          for (final record in records)
            {
              'type': record.type.name,
              'key': record.key,
              'payload': record.payload,
            },
        ],
      }),
    );
  }
}

SuggestionModule? _moduleByName(Object? name) {
  for (final value in SuggestionModule.values) {
    if (value.name == name) return value;
  }
  return null;
}