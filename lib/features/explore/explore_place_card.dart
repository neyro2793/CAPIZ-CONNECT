import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/services/external_actions.dart';
import '../suggestions/models/content_suggestion.dart';
import 'models/explore_place.dart';

class ExplorePlaceCard extends StatelessWidget {
  const ExplorePlaceCard({
    required this.place,
    required this.areaName,
    this.onDirectionRequest,
    super.key,
  });

  final ExplorePlace place;
  final String areaName;
  final Future<void> Function()? onDirectionRequest;

  Future<void> _openUri(BuildContext context, Uri uri) async {
    final opened = await ExternalActions.open(uri);
    if (!context.mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).text('actionUnavailable')),
      ),
    );
  }

  Future<void> _openDirections(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final destination = <String>[
      place.name,
      place.location ?? '$areaName, Capiz, Philippines',
    ].join(', ');
    await onDirectionRequest?.call();
    final opened = await ExternalActions.open(
      ExternalActions.routeDirectionsUri(destination),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.text(opened ? 'directionsOpenedNotice' : 'actionUnavailable'),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: colors.secondaryContainer,
                  child: Icon(_categoryIcon(place.category)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        place.location ?? areaName,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(place.summary),
            if (place.openingHours != null) ...[
              const SizedBox(height: 12),
              _PlaceDetail(
                icon: Icons.schedule_outlined,
                label: l10n.text('openingHours'),
                value: place.openingHours!,
              ),
            ],
            if (place.phoneNumbers.isNotEmpty) ...[
              const SizedBox(height: 12),
              _PlaceDetail(
                icon: Icons.call_outlined,
                label: l10n.text('publishedPhoneNumbers'),
                value: place.phoneNumbers.join('\n'),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              '${place.sourceTitle} • ${l10n.text('lastVerified')}: ${place.checkedOn}',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  key: Key('directions-${place.id}'),
                  onPressed: () => _openDirections(context),
                  icon: const Icon(Icons.directions_outlined),
                  label: Text(l10n.text('getDirections')),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      _openUri(context, Uri.parse(place.sourceUrl)),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(l10n.text('viewSource')),
                ),
                if (place.websiteUrl != null)
                  OutlinedButton.icon(
                    onPressed: () =>
                        _openUri(context, Uri.parse(place.websiteUrl!)),
                    icon: const Icon(Icons.language_outlined),
                    label: Text(l10n.text('officialWebsite')),
                  ),
                for (final phone in place.phoneNumbers)
                  OutlinedButton.icon(
                    onPressed: () =>
                        _openUri(context, ExternalActions.phoneUri(phone)),
                    icon: const Icon(Icons.call_outlined),
                    label: Text('${l10n.text('callPublishedNumber')}: $phone'),
                  ),
                OutlinedButton.icon(
                  key: Key('suggest-place-${place.id}'),
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.suggest,
                    arguments: SuggestionRequest(
                      module: SuggestionModule.explore,
                      action: SuggestionAction.update,
                      targetId: place.id,
                      targetName: place.name,
                    ),
                  ),
                  icon: const Icon(Icons.edit_note_outlined),
                  label: Text(l10n.text('suggestUpdate')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceDetail extends StatelessWidget {
  const _PlaceDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 3),
              Text(value),
            ],
          ),
        ),
      ],
    );
  }
}

IconData _categoryIcon(ExploreCategory category) {
  return switch (category) {
    ExploreCategory.nature => Icons.park_outlined,
    ExploreCategory.heritage => Icons.account_balance_outlined,
    ExploreCategory.beach => Icons.beach_access_outlined,
    ExploreCategory.culture => Icons.museum_outlined,
    ExploreCategory.shopping => Icons.storefront_outlined,
    ExploreCategory.dining => Icons.restaurant_outlined,
    ExploreCategory.stay => Icons.hotel_outlined,
  };
}
