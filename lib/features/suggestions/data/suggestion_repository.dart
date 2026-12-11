import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/content_suggestion.dart';

class PublishedContentRecord {
  const PublishedContentRecord({
    required this.type,
    required this.key,
    required this.payload,
  });

  final SuggestionModule type;
  final String key;
  final Map<String, Object?> payload;
}

abstract interface class SuggestionRepository {
  Future<bool> isSuperAdmin();
  Future<List<ContentSuggestion>> fetchOwn();
  Future<List<ContentSuggestion>> fetchInbox();
  Future<String> submit(ContentSuggestion suggestion);
  Future<void> reject(String id, String notes);
  Future<void> publish(
    String id,
    String contentKey,
    Map<String, Object?> payload,
    String notes,
  );
  Future<List<PublishedContentRecord>> fetchPublished();
}

class SupabaseSuggestionRepository implements SuggestionRepository {
  const SupabaseSuggestionRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<bool> isSuperAdmin() async {
    final rows = await _client
        .from('user_role_assignments')
        .select('id')
        .eq('role_code', 'super_admin')
        .filter('revoked_at', 'is', null)
        .limit(1);
    return rows.isNotEmpty;
  }

  @override
  Future<List<ContentSuggestion>> fetchOwn() => _fetchSuggestions();

  @override
  Future<List<ContentSuggestion>> fetchInbox() => _fetchSuggestions();

  Future<List<ContentSuggestion>> _fetchSuggestions() async {
    final rows = await _client
        .from('content_suggestions')
        .select(
          'id,module,action,target_id,target_name,details,source_url,created_at,status,review_notes',
        )
        .order('created_at', ascending: false);
    return rows
        .map(
          (row) => ContentSuggestion.fromRemote(Map<String, Object?>.from(row)),
        )
        .whereType<ContentSuggestion>()
        .toList();
  }

  @override
  Future<String> submit(ContentSuggestion suggestion) async {
    final id = await _client.rpc(
      'submit_content_suggestion',
      params: {
        'p_module': suggestion.module.name,
        'p_action': suggestion.action.name,
        'p_target_id': suggestion.targetId,
        'p_target_name': suggestion.targetName,
        'p_details': suggestion.details,
        'p_source_url': suggestion.sourceUrl,
      },
    );
    return id.toString();
  }

  @override
  Future<void> reject(String id, String notes) async {
    await _client.rpc(
      'reject_content_suggestion',
      params: {'p_suggestion_id': id, 'p_review_notes': notes},
    );
  }

  @override
  Future<void> publish(
    String id,
    String contentKey,
    Map<String, Object?> payload,
    String notes,
  ) async {
    await _client.rpc(
      'publish_content_suggestion',
      params: {
        'p_suggestion_id': id,
        'p_content_key': contentKey,
        'p_payload': payload,
        'p_review_notes': notes,
      },
    );
  }

  @override
  Future<List<PublishedContentRecord>> fetchPublished() async {
    final rows = await _client
        .from('published_content')
        .select('content_type,content_key,payload')
        .order('published_at', ascending: false);
    final records = <PublishedContentRecord>[];
    for (final row in rows) {
      final type = SuggestionModule.values
          .where((value) => value.name == row['content_type'])
          .firstOrNull;
      final key = row['content_key'];
      final payload = row['payload'];
      if (type == null || key is! String || payload is! Map) continue;
      records.add(
        PublishedContentRecord(
          type: type,
          key: key,
          payload: Map<String, Object?>.from(payload),
        ),
      );
    }
    return records;
  }
}
