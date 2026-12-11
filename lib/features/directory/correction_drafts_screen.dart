import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/services/external_actions.dart';
import '../../core/widgets/app_status_view.dart';
import 'data/directory_store.dart';
import 'models/directory_contact.dart';

class CorrectionDraftsScreen extends StatelessWidget {
  const CorrectionDraftsScreen({required this.store, super.key});

  final DirectoryStore store;

  Future<void> _shareDrafts(BuildContext context) async {
    final text = store.corrections
        .map(
          (draft) =>
              '${draft.contactName}\n${draft.details}\n'
              '${draft.sourceUrl ?? ''}\n'
              '${draft.createdAt.toLocal().toIso8601String()}',
        )
        .join('\n\n');
    final shared = await ExternalActions.shareText(text);
    if (!context.mounted || shared) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).text('actionUnavailable')),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    CorrectionDraft draft,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.text('deleteDraft')),
        content: Text(l10n.text('deleteDraftConfirmation')),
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
    if (confirmed == true) await store.deleteCorrection(draft.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.text('correctionDrafts')),
        actions: [
          AnimatedBuilder(
            animation: store,
            builder: (context, _) => IconButton(
              tooltip: l10n.text('shareDrafts'),
              onPressed: store.corrections.isEmpty
                  ? null
                  : () => _shareDrafts(context),
              icon: const Icon(Icons.share_outlined),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: store,
          builder: (context, _) {
            if (store.corrections.isEmpty) {
              return AppStatusView(
                status: AppStatus.empty,
                title: l10n.text('noCorrectionDrafts'),
                message: l10n.text('correctionDraftsEmptyMessage'),
              );
            }
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.text('correctionDraftsNotice')),
                  ),
                ),
                const SizedBox(height: 12),
                for (final draft in store.corrections)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  draft.contactName,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.text('deleteDraft'),
                                onPressed: () => _confirmDelete(context, draft),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                          Text(draft.details),
                          if (draft.sourceUrl != null) ...[
                            const SizedBox(height: 8),
                            Text(draft.sourceUrl!),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            draft.createdAt.toLocal().toIso8601String(),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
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
