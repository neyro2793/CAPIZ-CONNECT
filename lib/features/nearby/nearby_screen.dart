import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/services/app_usage_store.dart';
import '../../core/services/external_actions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_status_view.dart';
import '../directory/data/directory_store.dart';
import '../explore/data/explore_places_data.dart';
import '../explore/explore_place_card.dart';
import '../explore/models/explore_place.dart';
import '../geography/area_detail_screen.dart';
import '../geography/data/capiz_areas_data.dart';
import '../geography/models/capiz_area.dart';
import '../suggestions/data/published_content_store.dart';
import 'data/capiz_area_centers.dart';
import 'data/nearby_locator.dart';

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({
    required this.directoryStore,
    required this.usageStore,
    this.contentStore,
    this.initialAreaId,
    this.locator = const DeviceNearbyLocator(),
    super.key,
  });

  final DirectoryStore directoryStore;
  final AppUsageStore usageStore;
  final PublishedContentStore? contentStore;
  final String? initialAreaId;
  final NearbyLocator locator;

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  NearbyOutcome? _outcome;
  String? _manualAreaId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _detect();
  }

  Future<void> _detect() async {
    setState(() {
      _loading = true;
      _manualAreaId = null;
    });
    final outcome = await widget.locator.detect();
    if (!mounted) return;
    setState(() {
      _outcome = outcome;
      _loading = false;
    });
  }

  CapizArea? _areaById(String? id) {
    if (id == null) return null;
    for (final area in capizAreas) {
      if (area.id == id) return area;
    }
    return null;
  }

  Future<void> _openMaps(String query) async {
    final opened = await ExternalActions.open(
      ExternalActions.directionsUri(query),
    );
    if (!mounted || opened) return;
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
    final outcome = _outcome;
    final found = outcome is NearbyAreaFound ? outcome : null;
    final area =
        _areaById(_manualAreaId) ??
        _areaById(found?.nearest.areaId) ??
        _areaById(widget.initialAreaId);
    final places = area == null
        ? const <ExplorePlace>[]
        : (widget.contentStore?.places ?? explorePlaces)
              .where((place) => place.areaId == area.id)
              .toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.text('nearbyTitle'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_loading)
                    _LocatingCard(l10n: l10n)
                  else if (_manualAreaId != null && area != null)
                    _AreaHeader(
                      area: area,
                      distanceKm: null,
                      isManual: true,
                      l10n: l10n,
                    )
                  else if (found != null && area != null)
                    _AreaHeader(
                      area: area,
                      distanceKm: found.nearest.distanceKm,
                      isManual: false,
                      l10n: l10n,
                    )
                  else
                    _LocationProblem(
                      failure: outcome is NearbyAreaFailure
                          ? outcome.failure
                          : NearbyFailure.unavailable,
                      l10n: l10n,
                      onRetry: _detect,
                    ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    key: ValueKey('nearby-area-${area?.id ?? 'none'}'),
                    initialValue: area?.id,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.text('nearbyChooseArea'),
                      prefixIcon: const Icon(Icons.map_outlined),
                    ),
                    items: [
                      for (final option in capizAreas)
                        DropdownMenuItem(
                          value: option.id,
                          child: Text(option.name),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _manualAreaId = value);
                      }
                    },
                  ),
                  if (area != null) ...[
                    const SizedBox(height: 22),
                    Card(
                      color: colors.surfaceContainerLow,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.travel_explore,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    l10n.text('nearbyLiveListings'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.text('nearbyLiveListingsBody'),
                              style: TextStyle(color: colors.onSurfaceVariant),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _MapsChip(
                                  icon: Icons.bed_outlined,
                                  label: l10n.text('nearbyHotels'),
                                  onTap: () => _openMaps(
                                    'hotels in ${area.name}, Capiz, Philippines',
                                  ),
                                ),
                                _MapsChip(
                                  icon: Icons.restaurant_outlined,
                                  label: l10n.text('nearbyRestaurants'),
                                  onTap: () => _openMaps(
                                    'restaurants in ${area.name}, Capiz, Philippines',
                                  ),
                                ),
                                _MapsChip(
                                  icon: Icons.photo_camera_outlined,
                                  label: l10n.text('nearbyAttractions'),
                                  onTap: () => _openMaps(
                                    'tourist attractions in ${area.name}, Capiz, Philippines',
                                  ),
                                ),
                                _MapsChip(
                                  icon: Icons.local_hospital_outlined,
                                  label: l10n.text('nearbyHospitals'),
                                  onTap: () => _openMaps(
                                    'hospitals in ${area.name}, Capiz, Philippines',
                                  ),
                                ),
                                _MapsChip(
                                  icon: Icons.local_pharmacy_outlined,
                                  label: l10n.text('nearbyPharmacies'),
                                  onTap: () => _openMaps(
                                    'pharmacies in ${area.name}, Capiz, Philippines',
                                  ),
                                ),
                                _MapsChip(
                                  icon: Icons.account_balance_outlined,
                                  label: l10n.text('nearbyBanks'),
                                  onTap: () => _openMaps(
                                    'banks and ATMs in ${area.name}, Capiz, Philippines',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  _openMaps('${area.name}, Capiz, Philippines'),
                              icon: const Icon(Icons.map_outlined),
                              label: Text(l10n.text('nearbyOpenMap')),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.text('nearbyPlacesTitle'),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        TextButton(
                          key: const Key('nearbyOpenAreaPage'),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) => AreaDetailScreen(
                                area: area,
                                store: widget.directoryStore,
                                contentStore: widget.contentStore,
                              ),
                            ),
                          ),
                          child: Text(l10n.text('nearbyOpenAreaPage')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${places.length} ${l10n.text(places.length == 1 ? 'placeFound' : 'placesFound')}',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    if (places.isEmpty)
                      Card(
                        child: AppStatusView(
                          status: AppStatus.empty,
                          title: l10n.text('noTourismPlaces'),
                          message: l10n.text('noTourismPlacesMessage'),
                        ),
                      )
                    else
                      for (final place in places)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ExplorePlaceCard(
                            key: Key('nearby-place-${place.id}'),
                            place: place,
                            areaName: area.name,
                            onDirectionRequest:
                                widget.usageStore.recordDirectionRequest,
                          ),
                        ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    '${l10n.text('nearbySourceNote')} '
                    '$capizAreaCenterSourceTitle • '
                    '${l10n.text('lastVerified')}: $capizAreaCenterCheckedOn',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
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

class _LocatingCard extends StatelessWidget {
  const _LocatingCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Row(
          children: [
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(width: 18),
            Expanded(child: Text(l10n.text('nearbyFinding'))),
          ],
        ),
      ),
    );
  }
}

class _AreaHeader extends StatelessWidget {
  const _AreaHeader({
    required this.area,
    required this.distanceKm,
    required this.isManual,
    required this.l10n,
  });

  final CapizArea area;
  final double? distanceKm;
  final bool isManual;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final distance = distanceKm;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppTheme.heroGradient(colors, Theme.of(context).brightness),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.near_me, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.text(isManual ? 'nearbySelectedArea' : 'nearbyNearest'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            area.name,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.w900),
          ),
          if (distance != null) ...[
            const SizedBox(height: 4),
            Text(
              '${distance.toStringAsFixed(distance < 10 ? 1 : 0)} '
              '${l10n.text('nearbyKmFromCenter')}',
              style: const TextStyle(color: Colors.white),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            l10n.text(isManual ? 'nearbyManualNotice' : 'nearbyEstimateNotice'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.4,
            ),
          ),
          if (!isManual) ...[
            const SizedBox(height: 8),
            Text(
              l10n.text('nearbyPrivacyNotice'),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LocationProblem extends StatelessWidget {
  const _LocationProblem({
    required this.failure,
    required this.l10n,
    required this.onRetry,
  });

  final NearbyFailure failure;
  final AppLocalizations l10n;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final key = switch (failure) {
      NearbyFailure.serviceDisabled => 'nearbyServiceDisabled',
      NearbyFailure.permissionDenied => 'nearbyPermissionDenied',
      NearbyFailure.permissionDeniedForever => 'nearbyPermissionBlocked',
      NearbyFailure.outsideCapiz => 'nearbyOutsideCapiz',
      NearbyFailure.unavailable => 'nearbyUnavailable',
    };
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.location_off_outlined,
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.text('nearbyTitle'),
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(l10n.text(key)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.text('nearbyRetry')),
                ),
                if (failure == NearbyFailure.permissionDeniedForever)
                  OutlinedButton.icon(
                    onPressed: Geolocator.openAppSettings,
                    icon: const Icon(Icons.settings_outlined),
                    label: Text(l10n.text('nearbyOpenSettings')),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MapsChip extends StatelessWidget {
  const _MapsChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ActionChip(
      avatar: Icon(icon, size: 18, color: colors.primary),
      label: Text(label),
      onPressed: onTap,
      side: BorderSide(color: colors.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
  }
}
