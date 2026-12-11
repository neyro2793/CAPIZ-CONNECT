import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/services/external_actions.dart';
import '../../core/widgets/app_status_view.dart';
import '../directory/data/directory_store.dart';
import '../directory/directory_detail_screen.dart';
import '../directory/models/directory_contact.dart';
import 'data/module_resources_data.dart';
import 'models/module_resource.dart';

enum AppModule {
  tabang(
    titleKey: 'tabangTitle',
    summaryKey: 'tabangSummary',
    icon: Icons.volunteer_activism_outlined,
  ),
  explore(
    titleKey: 'exploreTitle',
    summaryKey: 'exploreSummary',
    icon: Icons.explore_outlined,
  ),
  community(
    titleKey: 'communityTitle',
    summaryKey: 'communitySummary',
    icon: Icons.groups_outlined,
  ),
  jobs(
    titleKey: 'jobsTitle',
    summaryKey: 'jobsSummary',
    icon: Icons.work_outline,
  ),
  barangay(
    titleKey: 'barangayTitle',
    summaryKey: 'barangaySummary',
    icon: Icons.location_city_outlined,
  );

  const AppModule({
    required this.titleKey,
    required this.summaryKey,
    required this.icon,
  });

  final String titleKey;
  final String summaryKey;
  final IconData icon;
}

class ModulePlaceholderScreen extends StatelessWidget {
  const ModulePlaceholderScreen({
    required this.module,
    required this.directoryStore,
    super.key,
  });

  final AppModule module;
  final DirectoryStore directoryStore;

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
    final resources = moduleResources[module.name] ?? const <ModuleResource>[];
    final contacts = _contactsForModule(module, directoryStore.contacts);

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
                        Icon(module.icon, size: 44, color: colors.primary),
                        const SizedBox(height: 18),
                        Text(
                          l10n.text(module.titleKey),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.text(module.summaryKey),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                if (module == AppModule.tabang) ...[
                  const SizedBox(height: 16),
                  Card(
                    color: colors.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.emergency_outlined,
                            color: colors.onErrorContainer,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.text('tabangDisclaimer'),
                              style: TextStyle(color: colors.onErrorContainer),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (contacts.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    l10n.text(
                      module == AppModule.tabang
                          ? 'essentialContacts'
                          : 'governmentContacts',
                    ),
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  for (final contact in contacts)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          key: Key('${module.name}-contact-${contact.id}'),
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
                ],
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
                            style: const TextStyle(fontWeight: FontWeight.w700),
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

List<DirectoryContact> _contactsForModule(
  AppModule module,
  List<DirectoryContact> contacts,
) {
  final categories = switch (module) {
    AppModule.tabang => const {
      DirectoryCategory.emergency,
      DirectoryCategory.fire,
      DirectoryCategory.police,
      DirectoryCategory.hospitals,
    },
    AppModule.barangay => const {DirectoryCategory.government},
    _ => const <DirectoryCategory>{},
  };
  final matches = contacts
      .where((contact) => categories.contains(contact.category))
      .toList();
  matches.sort((a, b) => a.name.compareTo(b.name));
  return matches;
}
