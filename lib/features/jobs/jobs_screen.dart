import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/services/external_actions.dart';
import '../../core/widgets/app_status_view.dart';
import '../modules/data/module_resources_data.dart';
import '../modules/models/module_resource.dart';
import '../suggestions/models/content_suggestion.dart';

class JobsScreen extends StatelessWidget {
  const JobsScreen({super.key});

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
    final resources = moduleResources['jobs'] ?? const <ModuleResource>[];
    const safetyTips = [
      'jobsSafetyTip1',
      'jobsSafetyTip2',
      'jobsSafetyTip3',
      'jobsSafetyTip4',
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.text('jobsTitle'))),
      body: SafeArea(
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
                            Icons.work_outline,
                            size: 44,
                            color: colors.primary,
                          ),
                          const SizedBox(height: 18),
                          Text(
                            l10n.text('jobsTitle'),
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.text('jobsSummary'),
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.text('jobsCareersTitle'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(l10n.text('jobsCareersBody')),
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
                            key: Key('jobs-resource-${resource.url}'),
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
                  const SizedBox(height: 14),
                  Card(
                    key: const Key('jobsSafetyCard'),
                    color: colors.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.shield_outlined,
                                color: colors.onSecondaryContainer,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.text('jobsSafetyTitle'),
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          for (final tipKey in safetyTips)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 2),
                                    child: Icon(
                                      Icons.check_circle_outline,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(l10n.text(tipKey))),
                                ],
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.text('jobsSafetyNote'),
                            style: Theme.of(context).textTheme.bodySmall,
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
                            l10n.text('jobsShareTitle'),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text(l10n.text('jobsShareBody')),
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            key: const Key('jobsSuggestButton'),
                            onPressed: () => Navigator.of(context).pushNamed(
                              AppRoutes.suggest,
                              arguments: const SuggestionRequest(
                                module: SuggestionModule.general,
                              ),
                            ),
                            icon: const Icon(Icons.add_link_outlined),
                            label: Text(l10n.text('jobsSuggestButton')),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            key: const Key('jobsMySuggestionsButton'),
                            onPressed: () => Navigator.of(context).pushNamed(
                              AppRoutes.suggestions,
                            ),
                            icon: const Icon(Icons.outbox_outlined),
                            label: Text(l10n.text('mySuggestions')),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}