import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/services/external_actions.dart';
import '../../core/widgets/app_status_view.dart';
import '../auth/auth_controller.dart';
import 'data/suggestion_repository.dart';
import 'data/suggestion_store.dart';
import 'models/content_suggestion.dart';

class SuggestionsScreen extends StatefulWidget {
  const SuggestionsScreen({
    required this.store,
    required this.authController,
    this.repository,
    super.key,
  });

  final SuggestionStore store;
  final AuthController authController;
  final SuggestionRepository? repository;

  @override
  State<SuggestionsScreen> createState() => _SuggestionsScreenState();
}

class _SuggestionsScreenState extends State<SuggestionsScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.authController.account != null && widget.repository != null) {
      _refresh();
    }
  }

  Future<void> _refresh() async {
    final repository = widget.repository;
    if (repository == null || _busy) return;
    setState(() => _busy = true);
    try {
      final remote = await repository.fetchOwn();
      await widget.store.replaceRemote(remote);
    } on Object {
      if (mounted) _showMessage('suggestionSyncFailed');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String key) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).text(key))),
    );
  }

  Future<void> _submit(ContentSuggestion suggestion) async {
    final repository = widget.repository;
    if (repository == null || _busy) return;
    setState(() => _busy = true);
    try {
      final remoteId = await repository.submit(suggestion);
      await widget.store.markSubmitted(suggestion.id, remoteId);
      if (mounted) _showMessage('suggestionSubmitted');
    } on Object {
      if (mounted) _showMessage('suggestionSubmitFailedSaved');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(ContentSuggestion suggestion) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.text('deleteDraft')),
        content: Text(l10n.text('deleteSuggestionConfirmation')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.text('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.text('delete')),
          ),
        ],
      ),
    );
    if (confirmed == true) await widget.store.deleteLocal(suggestion.id);
  }

  Future<void> _share() async {
    final text = widget.store.suggestions
        .map(
          (item) =>
              '${item.targetName}\n${item.details}\n${item.sourceUrl ?? ''}\n'
              '${item.createdAt.toLocal().toIso8601String()}',
        )
        .join('\n\n');
    final shared = await ExternalActions.shareText(text);
    if (!mounted || shared) return;
    _showMessage('actionUnavailable');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.text('mySuggestions')),
        actions: [
          IconButton(
            tooltip: l10n.text('refresh'),
            onPressed:
                _busy ||
                    widget.repository == null ||
                    widget.authController.account == null
                ? null
                : _refresh,
            icon: const Icon(Icons.refresh),
          ),
          AnimatedBuilder(
            animation: widget.store,
            builder: (context, _) => IconButton(
              tooltip: l10n.text('shareSuggestions'),
              onPressed: widget.store.suggestions.isEmpty ? null : _share,
              icon: const Icon(Icons.share_outlined),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addSuggestion'),
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.suggest),
        icon: const Icon(Icons.add),
        label: Text(l10n.text('newSuggestion')),
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: widget.store,
          builder: (context, _) {
            final suggestions = widget.store.suggestions;
            if (suggestions.isEmpty) {
              return AppStatusView(
                status: AppStatus.empty,
                title: l10n.text('noSuggestions'),
                message: l10n.text('noSuggestionsMessage'),
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              children: [
                Card(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.text('suggestionOutboxNotice')),
                  ),
                ),
                if (_busy) const LinearProgressIndicator(),
                for (final suggestion in suggestions)
                  Card(
                    key: Key('suggestion-${suggestion.id}'),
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
                            Text(suggestion.sourceUrl!),
                          ],
                          if (suggestion.reviewNotes != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              '${l10n.text('adminReviewNotes')}: ${suggestion.reviewNotes}',
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            suggestion.createdAt.toLocal().toIso8601String(),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (suggestion.isLocal) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (widget.repository != null &&
                                    widget.authController.account != null)
                                  FilledButton.tonalIcon(
                                    onPressed: _busy
                                        ? null
                                        : () => _submit(suggestion),
                                    icon: const Icon(Icons.send_outlined),
                                    label: Text(l10n.text('submitForReview')),
                                  ),
                                OutlinedButton.icon(
                                  onPressed: _busy
                                      ? null
                                      : () => _delete(suggestion),
                                  icon: const Icon(Icons.delete_outline),
                                  label: Text(l10n.text('deleteDraft')),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
