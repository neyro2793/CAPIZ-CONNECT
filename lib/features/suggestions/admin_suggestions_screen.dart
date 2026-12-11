import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/services/app_usage_store.dart';
import '../../core/widgets/app_status_view.dart';
import '../auth/auth_controller.dart';
import '../directory/data/directory_store.dart';
import 'data/published_content_codec.dart';
import 'data/published_content_store.dart';
import 'data/suggestion_repository.dart';
import 'models/content_suggestion.dart';

class AdminSuggestionsScreen extends StatefulWidget {
  const AdminSuggestionsScreen({
    required this.repository,
    required this.authController,
    required this.contentStore,
    required this.directoryStore,
    required this.usageStore,
    super.key,
  });

  final SuggestionRepository? repository;
  final AuthController authController;
  final PublishedContentStore contentStore;
  final DirectoryStore directoryStore;
  final AppUsageStore usageStore;

  @override
  State<AdminSuggestionsScreen> createState() => _AdminSuggestionsScreenState();
}

class _AdminSuggestionsScreenState extends State<AdminSuggestionsScreen> {
  List<ContentSuggestion> _suggestions = const [];
  bool _loading = true;
  bool _allowed = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repository = widget.repository;
    if (repository == null || widget.authController.account == null) {
      setState(() {
        _loading = false;
        _allowed = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final allowed = await repository.isSuperAdmin();
      final suggestions = allowed
          ? await repository.fetchInbox()
          : const <ContentSuggestion>[];
      if (!mounted) return;
      setState(() {
        _allowed = allowed;
        _suggestions = suggestions;
        _loading = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _showMessage(String key) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).text(key))),
    );
  }

  Future<void> _reject(ContentSuggestion suggestion) async {
    final l10n = AppLocalizations.of(context);
    var notes = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.text('rejectSuggestion')),
        content: TextFormField(
          onChanged: (value) => notes = value,
          maxLines: 4,
          decoration: InputDecoration(labelText: l10n.text('adminReviewNotes')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.text('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.text('rejectSuggestion')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.repository!.reject(suggestion.id, notes.trim());
      await _load();
      if (mounted) _showMessage('suggestionRejected');
    } on Object {
      if (mounted) _showMessage('adminActionFailed');
    }
  }

  Map<String, Object?> _initialPayload(ContentSuggestion suggestion) {
    final targetId = suggestion.targetId;
    if (targetId != null) {
      switch (suggestion.module) {
        case SuggestionModule.directory:
          for (final contact in widget.contentStore.contacts) {
            if (contact.id == targetId) {
              return PublishedContentCodec.directory(contact);
            }
          }
        case SuggestionModule.transport:
          for (final option in widget.contentStore.options) {
            if (option.id == targetId) {
              return PublishedContentCodec.transport(option);
            }
          }
        case SuggestionModule.explore:
          for (final place in widget.contentStore.places) {
            if (place.id == targetId) {
              return PublishedContentCodec.explore(place);
            }
          }
        case SuggestionModule.general:
          break;
      }
    }
    final id = _slug(suggestion.targetName);
    return switch (suggestion.module) {
      SuggestionModule.directory => {
        'id': id,
        'name': suggestion.targetName,
        'agency': '',
        'category': 'otherServices',
        'municipality': 'Roxas City',
        'areaId': 'roxas-city',
        'phoneNumbers': const [],
        'emailAddresses': const [],
        'sourceTitle': '',
        'sourceUrl': suggestion.sourceUrl ?? 'https://',
        'checkedOn': DateTime.now().toUtc().toIso8601String().substring(0, 10),
        'verification': 'sourceChecked',
      },
      SuggestionModule.transport => {
        'id': id,
        'origin': 'Roxas City',
        'destination': '',
        'originAreaId': 'roxas-city',
        'mode': 'other',
        'boardingPoint': '',
        'sourceTitle': '',
        'sourceUrl': suggestion.sourceUrl ?? 'https://',
        'checkedOn': DateTime.now().toUtc().toIso8601String().substring(0, 10),
      },
      SuggestionModule.explore => {
        'id': id,
        'areaId': 'roxas-city',
        'name': suggestion.targetName,
        'category': 'shopping',
        'summary': '',
        'location': 'Roxas City, Capiz',
        'sourceTitle': '',
        'sourceUrl': suggestion.sourceUrl ?? 'https://',
        'checkedOn': DateTime.now().toUtc().toIso8601String().substring(0, 10),
      },
      SuggestionModule.general => const {},
    };
  }

  Future<void> _publish(ContentSuggestion suggestion) async {
    final l10n = AppLocalizations.of(context);
    var contentKey = suggestion.targetId ?? _slug(suggestion.targetName);
    var payloadText = const JsonEncoder.withIndent('  ')
        .convert(_initialPayload(suggestion));
    var notes = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.text('approveAndPublish')),
        content: SizedBox(
          width: 640,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.text('publishPayloadNotice')),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('publishContentKey'),
                  initialValue: contentKey,
                  onChanged: (value) => contentKey = value,
                  readOnly: suggestion.action == SuggestionAction.update,
                  decoration: InputDecoration(
                    labelText: l10n.text('contentKey'),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('publishPayload'),
                  initialValue: payloadText,
                  onChanged: (value) => payloadText = value,
                  minLines: 12,
                  maxLines: 22,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                  decoration: InputDecoration(
                    labelText: l10n.text('reviewedRecordJson'),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  onChanged: (value) => notes = value,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n.text('adminReviewNotes'),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.text('cancel')),
          ),
          FilledButton.icon(
            key: const Key('confirmPublish'),
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.publish_outlined),
            label: Text(l10n.text('approveAndPublish')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final decoded = jsonDecode(payloadText);
      if (decoded is! Map) throw const FormatException();
      final key = contentKey.trim();
      final payload = Map<String, Object?>.from(decoded);
      if (payload['id'] != key) throw const FormatException();
      await widget.repository!.publish(
        suggestion.id,
        key,
        payload,
        notes.trim(),
      );
      await widget.contentStore.refresh();
      widget.directoryStore.replaceContacts(widget.contentStore.contacts);
      await _load();
      if (mounted) _showMessage('suggestionPublished');
    } on FormatException {
      if (mounted) _showMessage('publishInvalidJson');
    } on Object {
      if (mounted) _showMessage('adminActionFailed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.text('adminSuggestionReview')),
        actions: [
          IconButton(
            tooltip: l10n.text('refresh'),
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _failed
            ? AppStatusView(
                status: AppStatus.error,
                title: l10n.text('adminUnavailable'),
                message: l10n.text('adminUnavailableMessage'),
              )
            : !_allowed
            ? AppStatusView(
                status: AppStatus.error,
                title: l10n.text('adminAccessDenied'),
                message: l10n.text('adminAccessDeniedMessage'),
              )
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Card(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(l10n.text('adminReviewSecurityNotice')),
                    ),
                  ),
                  if (_suggestions.isEmpty)
                    Card(
                      child: AppStatusView(
                        status: AppStatus.empty,
                        title: l10n.text('noReviewSuggestions'),
                        message: l10n.text('noReviewSuggestionsMessage'),
                      ),
                    )
                  else
                    for (final suggestion in _suggestions)
                      Card(
                        key: Key('admin-suggestion-${suggestion.id}'),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  Chip(
                                    label: Text(
                                      l10n.text(
                                        'suggestionModule${suggestion.module.name}',
                                      ),
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      l10n.text(
                                        'suggestionStatus${suggestion.status.name}',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                suggestion.targetName,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 8),
                              Text(suggestion.details),
                              if (suggestion.sourceUrl != null) ...[
                                const SizedBox(height: 8),
                                SelectableText(suggestion.sourceUrl!),
                              ],
                              const SizedBox(height: 8),
                              Text(
                                suggestion.createdAt
                                    .toLocal()
                                    .toIso8601String(),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (suggestion.status ==
                                  SuggestionStatus.pending) ...[
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    if (suggestion.module !=
                                        SuggestionModule.general)
                                      FilledButton.icon(
                                        key: Key('publish-${suggestion.id}'),
                                        onPressed: () => _publish(suggestion),
                                        icon: const Icon(
                                          Icons.publish_outlined,
                                        ),
                                        label: Text(
                                          l10n.text('approveAndPublish'),
                                        ),
                                      ),
                                    OutlinedButton.icon(
                                      onPressed: () => _reject(suggestion),
                                      icon: const Icon(Icons.close),
                                      label: Text(
                                        l10n.text('rejectSuggestion'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                  const SizedBox(height: 16),
                  _LocalUsageCard(usageStore: widget.usageStore),
                ],
              ),
      ),
    );
  }
}

class _LocalUsageCard extends StatelessWidget {
  const _LocalUsageCard({required this.usageStore});

  final AppUsageStore usageStore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: AnimatedBuilder(
          animation: usageStore,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.insights_outlined, color: colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.text('usageTitle'),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l10n.text('adminLocalUsageSubtitle'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Text(l10n.text('usageDescription')),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _UsageMetric(
                      value: usageStore.appOpens,
                      label: l10n.text('appOpensOnDevice'),
                      icon: Icons.rocket_launch_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _UsageMetric(
                      value: usageStore.directionRequests,
                      label: l10n.text('directionRequestsOnDevice'),
                      icon: Icons.directions_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.text('usageRemoteNotice'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UsageMetric extends StatelessWidget {
  const _UsageMetric({
    required this.value,
    required this.label,
    required this.icon,
  });

  final int value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.primary),
          const SizedBox(height: 10),
          Text(
            '$value',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(label),
        ],
      ),
    );
  }
}

String _slug(String value) {
  final slug = value
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp('^-+|-+\$'), '');
  return slug.length >= 2 ? slug : 'new-record';
}
