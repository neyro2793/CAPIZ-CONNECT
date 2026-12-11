import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/services/external_actions.dart';
import '../suggestions/models/content_suggestion.dart';
import 'models/transport_option.dart';

class TransportOptionCard extends StatelessWidget {
  const TransportOptionCard({required this.option, super.key});

  final TransportOption option;

  Future<void> _openSource(BuildContext context) async {
    final opened = await ExternalActions.open(Uri.parse(option.sourceUrl));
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
    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(transportModeIcon(option.mode), color: colors.primary),
                Text(
                  '${option.origin} → ${option.destination}',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text(l10n.text(option.mode.titleKey))),
                if (option.operatorName != null)
                  Chip(label: Text(option.operatorName!)),
              ],
            ),
            const SizedBox(height: 16),
            _TransportDetail(
              icon: Icons.departure_board_outlined,
              label: l10n.text('boardingPoint'),
              value: option.boardingPoint,
            ),
            const SizedBox(height: 12),
            _TransportDetail(
              icon: Icons.payments_outlined,
              label: l10n.text('fare'),
              value: option.fare ?? l10n.text('fareNotPublished'),
            ),
            const SizedBox(height: 12),
            _TransportDetail(
              icon: Icons.schedule_outlined,
              label: l10n.text('schedule'),
              value: option.schedule ?? l10n.text('scheduleNotPublished'),
            ),
            if (option.serviceNotes != null) ...[
              const SizedBox(height: 12),
              _TransportDetail(
                icon: Icons.info_outline,
                label: l10n.text('serviceNotes'),
                value: option.serviceNotes!,
              ),
            ],
            const SizedBox(height: 16),
            Text(
              '${l10n.text('lastVerified')}: ${option.checkedOn}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            Text(option.sourceTitle),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _openSource(context),
                  icon: const Icon(Icons.link),
                  label: Text(l10n.text('viewSource')),
                ),
                OutlinedButton.icon(
                  key: Key('suggest-transport-${option.id}'),
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.suggest,
                    arguments: SuggestionRequest(
                      module: SuggestionModule.transport,
                      action: SuggestionAction.update,
                      targetId: option.id,
                      targetName: '${option.origin} → ${option.destination}',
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

class _TransportDetail extends StatelessWidget {
  const _TransportDetail({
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
        Icon(icon, size: 21, color: Theme.of(context).colorScheme.primary),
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

IconData transportModeIcon(TransportMode mode) {
  return switch (mode) {
    TransportMode.bus => Icons.directions_bus_outlined,
    TransportMode.van => Icons.airport_shuttle_outlined,
    TransportMode.jeepney => Icons.directions_transit_outlined,
    TransportMode.tricycle => Icons.pedal_bike_outlined,
    TransportMode.ferry => Icons.directions_boat_outlined,
    TransportMode.airplane => Icons.flight_outlined,
    TransportMode.other => Icons.commute_outlined,
  };
}
