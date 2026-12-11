import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/services/external_actions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_brand_mark.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _openSeafoodSource(BuildContext context) async {
    final opened = await ExternalActions.open(
      Uri.https('roxascity.gov.ph', '/roxas-city/'),
    );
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.text('aboutPageTitle'))),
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
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      gradient: AppTheme.heroGradient(
                        colors,
                        Theme.of(context).brightness,
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      children: [
                        const AppBrandMark(size: 92),
                        const SizedBox(height: 20),
                        Text(
                          l10n.text('appName'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.text('aboutMission'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                                height: 1.45,
                              ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            Text(
                              l10n.text('aboutVersion'),
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(color: Colors.white),
                            ),
                            Container(
                              key: const Key('betaBadge'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.6),
                                ),
                              ),
                              child: Text(
                                l10n.text('betaBadge'),
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.2,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.text('aboutPurposeTitle'),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 10),
                          Text(l10n.text('aboutPurpose')),
                          const SizedBox(height: 18),
                          _FeatureRow(
                            icon: Icons.contact_phone_outlined,
                            text: l10n.text('aboutFeatureDirectory'),
                          ),
                          _FeatureRow(
                            icon: Icons.explore_outlined,
                            text: l10n.text('aboutFeatureExplore'),
                          ),
                          _FeatureRow(
                            icon: Icons.directions_bus_outlined,
                            text: l10n.text('aboutFeatureTransport'),
                          ),
                          _FeatureRow(
                            icon: Icons.offline_bolt_outlined,
                            text: l10n.text('aboutFeatureLocal'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: colors.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.waves, color: colors.primary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.text('aboutSeafoodTitle'),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(l10n.text('aboutSeafoodDescription')),
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: () => _openSeafoodSource(context),
                            icon: const Icon(Icons.open_in_new),
                            label: Text(l10n.text('aboutSeafoodSource')),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.policy_outlined,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.text('legalAndPrivacy'),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            key: const Key('aboutPrivacyPolicy'),
                            onPressed: () =>
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.privacy),
                            icon: const Icon(Icons.privacy_tip_outlined),
                            label: Text(l10n.text('privacyPolicy')),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            key: const Key('aboutTerms'),
                            onPressed: () =>
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.terms),
                            icon: const Icon(Icons.gavel_outlined),
                            label: Text(l10n.text('termsOfService')),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(20),
                      leading: CircleAvatar(
                        radius: 28,
                        backgroundColor: colors.primaryContainer,
                        child: Icon(
                          Icons.code,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      title: Text(l10n.text('developerTitle')),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(l10n.text('developerCredit')),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.text('aboutTrustNotice'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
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

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
