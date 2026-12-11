enum SuggestionModule { directory, transport, explore, general }

enum SuggestionAction { add, update }

enum SuggestionStatus { local, pending, approved, rejected }

class ContentSuggestion {
  const ContentSuggestion({
    required this.id,
    required this.module,
    required this.action,
    required this.targetName,
    required this.details,
    required this.createdAt,
    this.targetId,
    this.sourceUrl,
    this.status = SuggestionStatus.local,
    this.reviewNotes,
  });

  final String id;
  final SuggestionModule module;
  final SuggestionAction action;
  final String? targetId;
  final String targetName;
  final String details;
  final String? sourceUrl;
  final DateTime createdAt;
  final SuggestionStatus status;
  final String? reviewNotes;

  bool get isLocal => status == SuggestionStatus.local;

  ContentSuggestion copyWith({
    String? id,
    SuggestionStatus? status,
    String? reviewNotes,
  }) {
    return ContentSuggestion(
      id: id ?? this.id,
      module: module,
      action: action,
      targetId: targetId,
      targetName: targetName,
      details: details,
      sourceUrl: sourceUrl,
      createdAt: createdAt,
      status: status ?? this.status,
      reviewNotes: reviewNotes ?? this.reviewNotes,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'module': module.name,
    'action': action.name,
    'targetId': targetId,
    'targetName': targetName,
    'details': details,
    'sourceUrl': sourceUrl,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
    'reviewNotes': reviewNotes,
  };

  static ContentSuggestion? tryParse(Map<String, Object?> json) {
    final id = json['id'];
    final targetName = json['targetName'];
    final details = json['details'];
    final createdAt = DateTime.tryParse(json['createdAt']?.toString() ?? '');
    final module = _enumByName(SuggestionModule.values, json['module']);
    final action = _enumByName(SuggestionAction.values, json['action']);
    final status = _enumByName(SuggestionStatus.values, json['status']);
    if (id is! String ||
        targetName is! String ||
        details is! String ||
        createdAt == null ||
        module == null ||
        action == null ||
        status == null) {
      return null;
    }
    return ContentSuggestion(
      id: id,
      module: module,
      action: action,
      targetId: json['targetId']?.toString(),
      targetName: targetName,
      details: details,
      sourceUrl: json['sourceUrl']?.toString(),
      createdAt: createdAt,
      status: status,
      reviewNotes: json['reviewNotes']?.toString(),
    );
  }

  static ContentSuggestion? fromRemote(Map<String, Object?> json) {
    return tryParse(<String, Object?>{
      'id': json['id'],
      'module': json['module'],
      'action': json['action'],
      'targetId': json['target_id'],
      'targetName': json['target_name'],
      'details': json['details'],
      'sourceUrl': json['source_url'],
      'createdAt': json['created_at'],
      'status': json['status'] ?? 'pending',
      'reviewNotes': json['review_notes'],
    });
  }
}

T? _enumByName<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}

class SuggestionRequest {
  const SuggestionRequest({
    this.module = SuggestionModule.general,
    this.action = SuggestionAction.add,
    this.targetId,
    this.targetName = '',
  });

  final SuggestionModule module;
  final SuggestionAction action;
  final String? targetId;
  final String targetName;
}
