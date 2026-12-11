import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/services/external_actions.dart';
import '../suggestions/models/content_suggestion.dart';
import 'data/directory_store.dart';
import 'models/directory_contact.dart';

class DirectoryDetailScreen extends StatefulWidget {
  const DirectoryDetailScreen({
    required this.contact,
    required this.store,
    super.key,
  });

  final DirectoryContact contact;
  final DirectoryStore store;

  @override
  State<DirectoryDetailScreen> createState() => _DirectoryDetailScreenState();
}

class _DirectoryDetailScreenState extends State<DirectoryDetailScreen> {
  DirectoryContact get contact => widget.contact;
  DirectoryStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.store.recordView(widget.contact.id);
    });
  }

  Future<void> _open(BuildContext context, Uri uri) async {
    final opened = await ExternalActions.open(uri);
    if (!context.mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).text('actionUnavailable')),
      ),
    );
  }

  Future<void> _share(BuildContext context) async {
    final channels = [
      ...contact.phoneNumbers.map((channel) => channel.value),
      ...contact.emailAddresses.map((channel) => channel.value),
    ];
    final text = StringBuffer()
      ..writeln(contact.name)
      ..writeln(contact.agency)
      ..writeln(contact.municipality)
      ..writeln(channels.join('\n'))
      ..writeln(
        '${AppLocalizations.of(context).text('source')}: '
        '${contact.sourceUrl}',
      )
      ..write(
        '${AppLocalizations.of(context).text('lastVerified')}: '
        '${contact.lastVerifiedOn}',
      );
    final shared = await ExternalActions.shareText(text.toString());
    if (!context.mounted || shared) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).text('actionUnavailable')),
      ),
    );
  }

  void _suggestUpdate(BuildContext context) {
    Navigator.of(context).pushNamed(
      AppRoutes.suggest,
      arguments: SuggestionRequest(
        module: SuggestionModule.directory,
        action: SuggestionAction.update,
        targetId: contact.id,
        targetName: contact.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final directionsQuery = [
      contact.name,
      contact.address,
      contact.municipality,
      'Capiz, Philippines',
    ].whereType<String>().where((value) => value.trim().isNotEmpty).join(', ');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.text('contactDetails')),
        actions: [
          AnimatedBuilder(
            animation: store,
            builder: (context, _) => IconButton(
              key: const Key('detailFavorite'),
              tooltip: l10n.text(
                store.isFavorite(contact.id)
                    ? 'removeFavorite'
                    : 'saveFavorite',
              ),
              onPressed: () => store.toggleFavorite(contact.id),
              icon: Icon(
                store.isFavorite(contact.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.text('shareContact'),
            onPressed: () => _share(context),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    _categoryIcon(contact.category),
                    size: 40,
                    color: colors.primary,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    contact.name,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    contact.agency,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: Icon(
                          contact.verification ==
                                  DirectoryVerification.sourceChecked
                              ? Icons.verified_outlined
                              : Icons.update,
                          size: 18,
                        ),
                        label: Text(
                          l10n.text(
                            contact.verification ==
                                    DirectoryVerification.sourceChecked
                                ? 'verified'
                                : 'needsUpdating',
                          ),
                        ),
                      ),
                      Chip(label: Text(l10n.text(contact.category.titleKey))),
                      Chip(label: Text(contact.municipality)),
                    ],
                  ),
                  if (contact.address != null) ...[
                    const SizedBox(height: 20),
                    _DetailTile(
                      icon: Icons.location_on_outlined,
                      title: l10n.text('publicAddress'),
                      value: contact.address!,
                    ),
                  ],
                  if (contact.serviceNotes != null) ...[
                    const SizedBox(height: 12),
                    _DetailTile(
                      icon: Icons.info_outline,
                      title: l10n.text('serviceNotes'),
                      value: contact.serviceNotes!,
                    ),
                  ],
                  if (contact.phoneNumbers.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      l10n.text('phoneNumbers'),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    for (final channel in contact.phoneNumbers)
                      Card(
                        key: Key('phone-${channel.value}'),
                        child: ListTile(
                          leading: const Icon(Icons.call_outlined),
                          title: Text(channel.value),
                          subtitle: Text(channel.label),
                          trailing: const Icon(Icons.open_in_new),
                          onTap: () => _open(
                            context,
                            ExternalActions.phoneUri(channel.value),
                          ),
                        ),
                      ),
                  ],
                  if (contact.emailAddresses.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      l10n.text('emailAddresses'),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    for (final channel in contact.emailAddresses)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.email_outlined),
                          title: Text(channel.value),
                          subtitle: Text(channel.label),
                          onTap: () => _open(
                            context,
                            ExternalActions.emailUri(channel.value),
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (contact.websiteUrl != null)
                        FilledButton.tonalIcon(
                          onPressed: () =>
                              _open(context, Uri.parse(contact.websiteUrl!)),
                          icon: const Icon(Icons.language),
                          label: Text(l10n.text('officialWebsite')),
                        ),
                      if (contact.socialUrl != null)
                        FilledButton.tonalIcon(
                          onPressed: () =>
                              _open(context, Uri.parse(contact.socialUrl!)),
                          icon: const Icon(Icons.public),
                          label: Text(l10n.text('officialSocialPage')),
                        ),
                      if (contact.address != null)
                        OutlinedButton.icon(
                          onPressed: () => _open(
                            context,
                            ExternalActions.directionsUri(directionsQuery),
                          ),
                          icon: const Icon(Icons.directions_outlined),
                          label: Text(l10n.text('getDirections')),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Card(
                    color: colors.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.fact_check_outlined,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.text('verificationAndSource'),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${l10n.text('lastVerified')}: ${contact.lastVerifiedOn}',
                          ),
                          const SizedBox(height: 6),
                          Text(contact.sourceTitle),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () =>
                                _open(context, Uri.parse(contact.sourceUrl)),
                            icon: const Icon(Icons.link),
                            label: Text(l10n.text('viewSource')),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l10n.text('sourceVerificationNotice'),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    key: const Key('reportCorrection'),
                    onPressed: () => _suggestUpdate(context),
                    icon: const Icon(Icons.report_gmailerrorred_outlined),
                    label: Text(l10n.text('reportCorrection')),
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

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(value),
            ],
          ),
        ),
      ],
    );
  }
}

IconData _categoryIcon(DirectoryCategory category) {
  return switch (category) {
    DirectoryCategory.hospitals => Icons.local_hospital_outlined,
    DirectoryCategory.fire => Icons.local_fire_department_outlined,
    DirectoryCategory.police => Icons.local_police_outlined,
    DirectoryCategory.emergency => Icons.emergency_outlined,
    DirectoryCategory.government => Icons.account_balance_outlined,
    DirectoryCategory.utilities => Icons.lightbulb_outline,
    DirectoryCategory.transportation => Icons.directions_bus_outlined,
    DirectoryCategory.otherServices => Icons.support_agent_outlined,
  };
}
