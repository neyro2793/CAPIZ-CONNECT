import 'package:capiz_connect/features/suggestions/data/suggestion_repository.dart';
import 'package:capiz_connect/features/suggestions/models/content_suggestion.dart';

class FakeSuggestionRepository implements SuggestionRepository {
  FakeSuggestionRepository({
    this.isAdmin = false,
    List<ContentSuggestion> suggestions = const [],
    List<PublishedContentRecord> published = const [],
  }) : suggestions = List.of(suggestions),
       published = List.of(published);

  bool isAdmin;
  final List<ContentSuggestion> suggestions;
  final List<PublishedContentRecord> published;
  Object? submitError;
  Object? publishError;
  Object? publishedError;
  int submitCalls = 0;
  int publishCalls = 0;
  String? publishedKey;
  Map<String, Object?>? publishedPayload;

  @override
  Future<bool> isSuperAdmin() async => isAdmin;

  @override
  Future<List<ContentSuggestion>> fetchOwn() async => List.of(suggestions);

  @override
  Future<List<ContentSuggestion>> fetchInbox() async => List.of(suggestions);

  @override
  Future<String> submit(ContentSuggestion suggestion) async {
    submitCalls++;
    final error = submitError;
    if (error != null) throw error;
    final id = 'remote-$submitCalls';
    suggestions.add(
      suggestion.copyWith(id: id, status: SuggestionStatus.pending),
    );
    return id;
  }

  @override
  Future<void> reject(String id, String notes) async {
    final index = suggestions.indexWhere((item) => item.id == id);
    suggestions[index] = suggestions[index].copyWith(
      status: SuggestionStatus.rejected,
      reviewNotes: notes,
    );
  }

  @override
  Future<void> publish(
    String id,
    String contentKey,
    Map<String, Object?> payload,
    String notes,
  ) async {
    publishCalls++;
    publishedKey = contentKey;
    publishedPayload = payload;
    final error = publishError;
    if (error != null) throw error;
    final index = suggestions.indexWhere((item) => item.id == id);
    final suggestion = suggestions[index];
    suggestions[index] = suggestion.copyWith(
      status: SuggestionStatus.approved,
      reviewNotes: notes,
    );
    published.removeWhere(
      (record) => record.type == suggestion.module && record.key == contentKey,
    );
    published.add(
      PublishedContentRecord(
        type: suggestion.module,
        key: contentKey,
        payload: payload,
      ),
    );
  }

  @override
  Future<List<PublishedContentRecord>> fetchPublished() async {
    final error = publishedError;
    if (error != null) throw error;
    return List.of(published);
  }
}
