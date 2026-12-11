import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/services/external_actions.dart';
import '../../core/widgets/app_status_view.dart';
import '../directory/data/directory_store.dart';
import '../directory/directory_detail_screen.dart';
import '../directory/models/directory_contact.dart';
import '../geography/area_directory_screen.dart';
import '../modules/data/module_resources_data.dart';
import '../modules/models/module_resource.dart';
import '../suggestions/data/published_content_store.dart';
import '../suggestions/models/content_suggestion.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({
    required this.directoryStore,
    this.contentStore,
    super.key,
  });

  final DirectoryStore directoryStore;
  final PublishedContentStore? contentStore;

  Future<void> _openResource(
    BuildContext context,
    ModuleResource resource,
  ) async {
    final opened = await ExternalActions.open(Uri.parse(resource.url));
    if (!context.mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).text('actionUnavailable')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final offices = directoryStore.contacts
        .where(
          (contact) =>
              contact.category == DirectoryCategory.government ||
              contact.category == DirectoryCategory.utilities,
        )
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final resources =
        moduleResources['community'] ?? const <ModuleResource>[];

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
                Card(
                  color: colors.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.groups_outlined,
                          size: 44,
                          color: colors.primary,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          l10n.text('communityTitle'),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.text('communitySummary'),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: colors.secondaryContainer,
                              child: const Icon(Icons.location_city_outlined),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                l10n.text('communityBarangaysTitle'),
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(l10n.text('communityBarangaysBody')),
                        const SizedBox(height: 14),
                        FilledButton.tonalIcon(
                          key: const Key('communityBarangaysButton'),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) => AreaDirectoryScreen(
                                directoryStore: directoryStore,
                                contentStore: contentStore,
                                barangayMode: true,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.search),
                          label: Text(l10n.text('communityBarangaysButton')),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.text('communityParticipateTitle'),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(l10n.text('communityParticipateBody')),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          key: const Key('communitySuggestButton'),
                          onPressed: () => Navigator.of(context).pushNamed(
                            AppRoutes.suggest,
                            arguments: const SuggestionRequest(
                              module: SuggestionModule.directory,
                            ),
                          ),
                          icon: const Icon(Icons.person_add_alt_outlined),
                          label: Text(l10n.text('suggestAdditionUpdate')),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          key: const Key('communityMySuggestionsButton'),
                          onPressed: () =>
                              Navigator.of(context).pushNamed(
                                AppRoutes.suggestions,
                              ),
                          icon: const Icon(Icons.outbox_outlined),
                          label: Text(l10n.text('mySuggestions')),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.text('communityOfficesTitle'),
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    TextButton(
                      key: const Key('communityDirectoryButton'),
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.directory),
                      child: Text(l10n.text('openDirectory')),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.text('communityOfficesBody'),
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                if (offices.isEmpty)
                  Card(
                    child: AppStatusView(
                      status: AppStatus.empty,
                      title: l10n.text('noContactMatches'),
                      message: l10n.text('tryAnotherSearch'),
                    ),
                  )
                else
                  for (final contact in offices)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          key: Key('community-office-${contact.id}'),
                          leading: const Icon(Icons.contact_phone_outlined),
                          title: Text(contact.name),
                          subtitle: Text(
                            '${contact.agency}\n${contact.municipality}',
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) => DirectoryDetailScreen(
                                contact: contact,
                                store: directoryStore,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                const SizedBox(height: 24),
                Text(
                  l10n.text('officialResources'),
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(l10n.text('officialResourcesNotice')),
                const SizedBox(height: 12),
                if (resources.isEmpty)
                  Card(
                    child: AppStatusView(
                      status: AppStatus.empty,
                      title: l10n.text('noOfficialResources'),
                      message: l10n.text('officialResourcesEmptyMessage'),
                    ),
                  )
                else
                  for (final resource in resources)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        color: colors.surfaceContainerLow,
                        child: ListTile(
                          minVerticalPadding: 16,
                          leading: CircleAvatar(
                            backgroundColor: colors.secondaryContainer,
                            child: const Icon(Icons.public),
                          ),
                          title: Text(
                            resource.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${resource.description}\n${resource.sourceLabel} • '
                              '${l10n.text('lastVerified')}: ${resource.checkedOn}',
                            ),
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.open_in_new),
                          onTap: () => _openResource(context, resource),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}