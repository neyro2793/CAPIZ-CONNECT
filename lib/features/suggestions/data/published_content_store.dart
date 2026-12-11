import 'package:material_ui/material_ui.dart';

import '../../directory/data/official_directory_data.dart';
import '../../directory/models/directory_contact.dart';
import '../../explore/data/explore_places_data.dart';
import '../../explore/models/explore_place.dart';
import '../../transport/data/transport_data.dart';
import '../../transport/models/transport_option.dart';
import '../models/content_suggestion.dart';
import 'published_content_cache.dart';
import 'published_content_codec.dart';
import 'suggestion_repository.dart';

class PublishedContentStore extends ChangeNotifier {
  PublishedContentStore({
    this._repository,
    PublishedContentCache? cache,
    List<DirectoryContact> baseContacts = officialDirectoryContacts,
    List<TransportOption> baseOptions = transportOptions,
    List<ExplorePlace> basePlaces = explorePlaces,
  }) : _cache = cache,
       _baseContacts = baseContacts,
       _baseOptions = baseOptions,
       _basePlaces = basePlaces,
       _contacts = baseContacts,
       _options = baseOptions,
       _places = basePlaces {
    final snapshot = cache?.read();
    if (snapshot != null) {
      _applyRecords(snapshot.records);
      _lastSyncedAt = snapshot.savedAt;
    }
  }

  final SuggestionRepository? _repository;
  final PublishedContentCache? _cache;
  final List<DirectoryContact> _baseContacts;
  final List<TransportOption> _baseOptions;
  final List<ExplorePlace> _basePlaces;

  List<DirectoryContact> _contacts;
  List<TransportOption> _options;
  List<ExplorePlace> _places;
  DateTime? _lastSyncedAt;
  bool _isLoading = false;
  bool _loadFailed = false;

  List<DirectoryContact> get contacts => List.unmodifiable(_contacts);
  List<TransportOption> get options => List.unmodifiable(_options);
  List<ExplorePlace> get places => List.unmodifiable(_places);

  /// When the last successful remote fetch happened, or when the cache that
  /// is currently shown on screen was saved.
  DateTime? get lastSyncedAt => _lastSyncedAt;
  bool get isLoading => _isLoading;
  bool get loadFailed => _loadFailed;
  bool get isRemoteConfigured => _repository != null;

  Future<bool> refresh() async {
    final repository = _repository;
    if (repository == null || _isLoading) return false;
    _isLoading = true;
    _loadFailed = false;
    notifyListeners();
    try {
      final records = await repository.fetchPublished();
      _applyRecords(records);
      final syncedAt = DateTime.now().toUtc();
      _lastSyncedAt = syncedAt;
      _isLoading = false;
      notifyListeners();
      try {
        await _cache?.save(records, syncedAt);
      } on Object {
        // Persisting the offline snapshot is best-effort.
      }
      return true;
    } on Object {
      _isLoading = false;
      _loadFailed = true;
      notifyListeners();
      return false;
    }
  }

  void _applyRecords(List<PublishedContentRecord> records) {
    var contacts = List<DirectoryContact>.of(_baseContacts);
    var options = List<TransportOption>.of(_baseOptions);
    var places = List<ExplorePlace>.of(_basePlaces);
    for (final record in records) {
      switch (record.type) {
        case SuggestionModule.directory:
          final parsed = PublishedContentCodec.parseDirectory(record.payload);
          if (parsed != null && parsed.id == record.key) {
            contacts = _upsert(contacts, parsed);
          }
        case SuggestionModule.transport:
          final parsed = PublishedContentCodec.parseTransport(record.payload);
          if (parsed != null && parsed.id == record.key) {
            options = _upsert(options, parsed);
          }
        case SuggestionModule.explore:
          final parsed = PublishedContentCodec.parseExplore(record.payload);
          if (parsed != null && parsed.id == record.key) {
            places = _upsert(places, parsed);
          }
        case SuggestionModule.general:
          break;
      }
    }
    _contacts = contacts;
    _options = options;
    _places = places;
  }
}

List<T> _upsert<T>(List<T> items, T value) {
  String idOf(T item) => switch (item) {
    DirectoryContact contact => contact.id,
    TransportOption option => option.id,
    ExplorePlace place => place.id,
    _ => throw ArgumentError('Unsupported content model'),
  };
  final result = items.where((item) => idOf(item) != idOf(value)).toList();
  result.add(value);
  return result;
}