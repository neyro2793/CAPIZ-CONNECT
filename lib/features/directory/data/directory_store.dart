import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../geography/data/capiz_areas_data.dart';
import '../../geography/models/capiz_area.dart';
import '../models/directory_contact.dart';
import 'official_directory_data.dart';

class DirectoryStore extends ChangeNotifier {
  DirectoryStore._(
    this._preferences,
    List<DirectoryContact> contacts,
    this.areas,
  ) : _contacts = List.of(contacts),
      _favoriteIds = (_preferences.getStringList(_favoritesKey) ?? []).toSet(),
      _recentIds = List.of(
        _preferences.getStringList(_recentKey) ?? const <String>[],
      ),
      _corrections = _readCorrections(_preferences);

  static const _favoritesKey = 'directory.favorites';
  static const _recentKey = 'directory.recent';
  static const _recentLimit = 12;
  static const _correctionsKey = 'directory.corrections';

  final SharedPreferences _preferences;
  final List<DirectoryContact> _contacts;
  final Set<String> _favoriteIds;
  final List<String> _recentIds;
  final List<CorrectionDraft> _corrections;

  static Future<DirectoryStore> load({
    List<DirectoryContact> contacts = officialDirectoryContacts,
    List<CapizArea> areas = capizAreas,
  }) async {
    return DirectoryStore._(
      await SharedPreferences.getInstance(),
      contacts,
      areas,
    );
  }

  final List<CapizArea> areas;

  List<DirectoryContact> get contacts => List.unmodifiable(_contacts);

  void replaceContacts(List<DirectoryContact> contacts) {
    _contacts
      ..clear()
      ..addAll(contacts);
    notifyListeners();
  }

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  List<CorrectionDraft> get corrections => List.unmodifiable(_corrections);

  List<DirectoryContact> get favoriteContacts {
    final matches = _contacts
        .where((contact) => _favoriteIds.contains(contact.id))
        .toList();
    matches.sort((a, b) => a.name.compareTo(b.name));
    return matches;
  }

  List<DirectoryContact> get recentContacts => [
    for (final id in _recentIds)
      for (final contact in _contacts)
        if (contact.id == id) contact,
  ];

  int get savedContactCount => {..._favoriteIds, ..._recentIds}.length;

  Future<void> recordView(String contactId) async {
    if (!_contacts.any((contact) => contact.id == contactId)) return;
    _recentIds
      ..remove(contactId)
      ..insert(0, contactId);
    if (_recentIds.length > _recentLimit) {
      _recentIds.removeRange(_recentLimit, _recentIds.length);
    }
    await _preferences.setStringList(_recentKey, _recentIds);
    notifyListeners();
  }

  bool isFavorite(String contactId) => _favoriteIds.contains(contactId);

  List<String> get municipalities {
    final values = {
      ...areas.map((area) => area.name),
      ...contacts
          .where((contact) => contact.municipality != 'Capiz')
          .map((contact) => contact.municipality),
    }.toList();
    values.sort();
    return values;
  }

  bool matchesArea(DirectoryContact contact, String municipality) {
    return contact.municipality == municipality ||
        (contact.municipality == 'Capiz' &&
            contact.category == DirectoryCategory.emergency);
  }

  List<DirectoryContact> contactsForArea(CapizArea area) {
    final matches = contacts
        .where((contact) => matchesArea(contact, area.name))
        .toList();
    matches.sort((a, b) => a.name.compareTo(b.name));
    return matches;
  }

  Future<void> toggleFavorite(String contactId) async {
    if (!_favoriteIds.add(contactId)) {
      _favoriteIds.remove(contactId);
    }
    await _preferences.setStringList(_favoritesKey, _favoriteIds.toList());
    notifyListeners();
  }

  Future<void> addCorrection({
    required DirectoryContact contact,
    required String details,
    String? sourceUrl,
  }) async {
    final now = DateTime.now().toUtc();
    _corrections.insert(
      0,
      CorrectionDraft(
        id: '${now.microsecondsSinceEpoch}-${contact.id}',
        contactId: contact.id,
        contactName: contact.name,
        details: details.trim(),
        sourceUrl: sourceUrl?.trim().isEmpty ?? true ? null : sourceUrl!.trim(),
        createdAt: now,
      ),
    );
    await _saveCorrections();
    notifyListeners();
  }

  Future<void> deleteCorrection(String id) async {
    _corrections.removeWhere((correction) => correction.id == id);
    await _saveCorrections();
    notifyListeners();
  }

  Future<void> _saveCorrections() async {
    await _preferences.setStringList(
      _correctionsKey,
      _corrections.map((draft) => jsonEncode(draft.toJson())).toList(),
    );
  }

  static List<CorrectionDraft> _readCorrections(SharedPreferences preferences) {
    final drafts = <CorrectionDraft>[];
    for (final encoded
        in preferences.getStringList(_correctionsKey) ?? const <String>[]) {
      try {
        final decoded = jsonDecode(encoded);
        if (decoded is! Map<String, Object?>) continue;
        final draft = CorrectionDraft.tryParse(decoded);
        if (draft != null) drafts.add(draft);
      } on FormatException {
        continue;
      }
    }
    return drafts;
  }
}
