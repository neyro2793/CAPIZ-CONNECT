import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/content_suggestion.dart';

class SuggestionStore extends ChangeNotifier {
  SuggestionStore._(this._preferences) : _suggestions = _read(_preferences);

  static const _storageKey = 'content.suggestions.v1';
  static const _legacyImportedKey = 'content.suggestions.legacyImported';

  final SharedPreferences _preferences;
  final List<ContentSuggestion> _suggestions;

  List<ContentSuggestion> get suggestions => List.unmodifiable(_suggestions);

  static Future<SuggestionStore> load() async {
    final preferences = await SharedPreferences.getInstance();
    final store = SuggestionStore._(preferences);
    if (!(preferences.getBool(_legacyImportedKey) ?? false)) {
      store._importLegacyCorrections(preferences);
      await store._save();
      await preferences.setBool(_legacyImportedKey, true);
    }
    return store;
  }

  void _importLegacyCorrections(SharedPreferences preferences) {
    final existingIds = _suggestions.map((item) => item.id).toSet();
    for (final encoded
        in preferences.getStringList('directory.corrections') ??
            const <String>[]) {
      try {
        final decoded = jsonDecode(encoded);
        if (decoded is! Map) continue;
        final oldId = decoded['id']?.toString();
        final contactId = decoded['contactId']?.toString();
        final contactName = decoded['contactName']?.toString();
        final details = decoded['details']?.toString();
        final createdAt = DateTime.tryParse(
          decoded['createdAt']?.toString() ?? '',
        );
        if (oldId == null ||
            contactId == null ||
            contactName == null ||
            details == null ||
            createdAt == null) {
          continue;
        }
        final id = 'local-legacy-$oldId';
        if (!existingIds.add(id)) continue;
        _suggestions.add(
          ContentSuggestion(
            id: id,
            module: SuggestionModule.directory,
            action: SuggestionAction.update,
            targetId: contactId,
            targetName: contactName,
            details: details,
            sourceUrl: decoded['sourceUrl']?.toString(),
            createdAt: createdAt,
          ),
        );
      } on FormatException {
        continue;
      }
    }
  }

  Future<ContentSuggestion> add({
    required SuggestionModule module,
    required SuggestionAction action,
    required String targetName,
    required String details,
    String? targetId,
    String? sourceUrl,
  }) async {
    final now = DateTime.now().toUtc();
    final suggestion = ContentSuggestion(
      id: 'local-${now.microsecondsSinceEpoch}',
      module: module,
      action: action,
      targetId: targetId,
      targetName: targetName.trim(),
      details: details.trim(),
      sourceUrl: sourceUrl?.trim().isEmpty ?? true ? null : sourceUrl!.trim(),
      createdAt: now,
    );
    _suggestions.insert(0, suggestion);
    await _save();
    notifyListeners();
    return suggestion;
  }

  Future<void> markSubmitted(String localId, String remoteId) async {
    final index = _suggestions.indexWhere((item) => item.id == localId);
    if (index < 0) return;
    _suggestions[index] = _suggestions[index].copyWith(
      id: remoteId,
      status: SuggestionStatus.pending,
    );
    await _save();
    notifyListeners();
  }

  Future<void> replaceRemote(Iterable<ContentSuggestion> remote) async {
    _suggestions
      ..removeWhere((item) => !item.isLocal)
      ..addAll(remote);
    _suggestions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _save();
    notifyListeners();
  }

  Future<void> deleteLocal(String id) async {
    _suggestions.removeWhere((item) => item.id == id && item.isLocal);
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    await _preferences.setStringList(
      _storageKey,
      _suggestions.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  static List<ContentSuggestion> _read(SharedPreferences preferences) {
    final suggestions = <ContentSuggestion>[];
    for (final encoded
        in preferences.getStringList(_storageKey) ?? const <String>[]) {
      try {
        final decoded = jsonDecode(encoded);
        if (decoded is! Map) continue;
        final suggestion = ContentSuggestion.tryParse(
          Map<String, Object?>.from(decoded),
        );
        if (suggestion != null) suggestions.add(suggestion);
      } on FormatException {
        continue;
      }
    }
    return suggestions;
  }
}
