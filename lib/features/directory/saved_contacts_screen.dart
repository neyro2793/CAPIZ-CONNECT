import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/app_status_view.dart';
import 'data/directory_store.dart';
import 'directory_detail_screen.dart';
import 'models/directory_contact.dart';

class SavedContactsScreen extends StatelessWidget {
  const SavedContactsScreen({required this.store, super.key});

  final DirectoryStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.text('savedRecent'))),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final favorites = store.favoriteContacts;
          final favoriteIds = favorites.map((contact) => contact.id).toSet();
          final recent = store.recentContacts
              .where((contact) => !favoriteIds.contains(contact.id))
              .toList();

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (favorites.isEmpty && recent.isEmpty)
                        Card(
                          child: AppStatusView(
                            status: AppStatus.empty,
                            title: l10n.text('nothingSavedYet'),
                            message: l10n.text('savedRecentEmptyMessage'),
                          ),
                        )
                      else ...[
                        if (favorites.isNotEmpty) ...[
                          _SectionTitle(
                            title:
                                '${l10n.text('favoritesSection')} (${favorites.length})',
                          ),
                          for (final contact in favorites)
                            _SavedContactTile(
                              key: Key('saved-${contact.id}'),
                              contact: contact,
                              store: store,
                            ),
                        ],
                        if (recent.isNotEmpty) ...[
                          if (favorites.isNotEmpty)
                            const SizedBox(height: 22),
                          _SectionTitle(
                            title:
                                '${l10n.text('recentlyViewed')} (${recent.length})',
                          ),
                          for (final contact in recent)
                            _SavedContactTile(
                              key: Key('recent-${contact.id}'),
                              contact: contact,
                              store: store,
                            ),
                        ],
                        const SizedBox(height: 12),
                        Text(
                          l10n.text('savedRecentNotice'),
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _SavedContactTile extends StatelessWidget {
  const _SavedContactTile({
    required this.contact,
    required this.store,
    super.key,
  });

  final DirectoryContact contact;
  final DirectoryStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        color: colors.surfaceContainerLow,
        child: ListTile(
          minVerticalPadding: 14,
          leading: CircleAvatar(
            backgroundColor: colors.primaryContainer,
            child: Icon(
              Icons.contact_phone_outlined,
              color: colors.primary,
            ),
          ),
          title: Text(
            contact.name,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${contact.agency}\n${contact.municipality} • '
              '${l10n.text(contact.category.titleKey)}',
            ),
          ),
          isThreeLine: true,
          trailing: IconButton(
            key: Key('saved-favorite-${contact.id}'),
            tooltip: l10n.text(
              store.isFavorite(contact.id) ? 'removeFavorite' : 'saveFavorite',
            ),
            onPressed: () => store.toggleFavorite(contact.id),
            icon: Icon(
              store.isFavorite(contact.id)
                  ? Icons.favorite
                  : Icons.favorite_border,
            ),
          ),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) =>
                  DirectoryDetailScreen(contact: contact, store: store),
            ),
          ),
        ),
      ),
    );
  }
}