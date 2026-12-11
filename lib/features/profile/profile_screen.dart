import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_controller.dart';
import '../auth/email_auth_screen.dart';
import '../directory/data/directory_store.dart';
import '../directory/saved_contacts_screen.dart';
import '../suggestions/data/suggestion_repository.dart';
import '../suggestions/data/suggestion_store.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    required this.themeMode,
    required this.colorPalette,
    required this.locale,
    required this.directoryStore,
    required this.authController,
    required this.suggestionStore,
    required this.onThemeModeChanged,
    required this.onColorPaletteChanged,
    required this.onLocaleChanged,
    this.suggestionRepository,
    super.key,
  });

  final ThemeMode themeMode;
  final AppColorPalette colorPalette;
  final Locale locale;
  final DirectoryStore directoryStore;
  final AuthController authController;
  final SuggestionStore suggestionStore;
  final SuggestionRepository? suggestionRepository;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<AppColorPalette> onColorPaletteChanged;
  final ValueChanged<Locale> onLocaleChanged;

  void _showNotice(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.text('profileSettings'),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 18),
                _AccountCard(controller: authController),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.text('preferences'),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 18),
                        DropdownButtonFormField<ThemeMode>(
                          key: ValueKey('theme-${themeMode.name}'),
                          isExpanded: true,
                          initialValue: themeMode,
                          decoration: InputDecoration(
                            labelText: l10n.text('theme'),
                            prefixIcon: const Icon(Icons.brightness_6_outlined),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: ThemeMode.system,
                              child: Text(l10n.text('system')),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.light,
                              child: Text(l10n.text('light')),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.dark,
                              child: Text(l10n.text('dark')),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null && value != themeMode) {
                              onThemeModeChanged(value);
                              _showNotice(
                                context,
                                l10n.text('themeChangeNotice'),
                              );
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<AppColorPalette>(
                          key: ValueKey('palette-${colorPalette.name}'),
                          isExpanded: true,
                          initialValue: colorPalette,
                          decoration: InputDecoration(
                            labelText: l10n.text('colorTheme'),
                            prefixIcon: const Icon(Icons.water_drop_outlined),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: AppColorPalette.ocean,
                              child: Text(l10n.text('oceanTheme')),
                            ),
                            DropdownMenuItem(
                              value: AppColorPalette.civic,
                              child: Text(l10n.text('civicTheme')),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null && value != colorPalette) {
                              onColorPaletteChanged(value);
                              _showNotice(
                                context,
                                l10n.text('colorThemeChangeNotice'),
                              );
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<Locale>(
                          key: ValueKey('locale-${locale.languageCode}'),
                          isExpanded: true,
                          initialValue: locale,
                          decoration: InputDecoration(
                            labelText: l10n.text('language'),
                            prefixIcon: const Icon(Icons.translate),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: const Locale('en'),
                              child: Text(l10n.text('english')),
                            ),
                            DropdownMenuItem(
                              value: const Locale('fil'),
                              child: Text(l10n.text('filipino')),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null && value != locale) {
                              onLocaleChanged(value);
                              _showNotice(
                                context,
                                l10n.text('languageChangeNotice'),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        directoryStore,
                        suggestionStore,
                        authController,
                      ]),
                      builder: (context, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.text('savedOnDevice'),
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text(l10n.text('localDataDescription')),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            key: const Key('viewFavorites'),
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (context) =>
                                    SavedContactsScreen(store: directoryStore),
                              ),
                            ),
                            icon: const Icon(Icons.bookmark_outline),
                            label: Text(
                              '${l10n.text('savedRecent')} '
                              '(${directoryStore.savedContactCount})',
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            key: const Key('viewCorrectionDrafts'),
                            onPressed: () =>
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.suggestions),
                            icon: const Icon(Icons.outbox_outlined),
                            label: Text(
                              '${l10n.text('mySuggestions')} '
                              '(${suggestionStore.suggestions.length})',
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            key: const Key('newSuggestionProfile'),
                            onPressed: () =>
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.suggest),
                            icon: const Icon(Icons.add_comment_outlined),
                            label: Text(l10n.text('suggestAdditionUpdate')),
                          ),
                          if (suggestionRepository != null &&
                              authController.account != null) ...[
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              key: const Key('adminReviewButton'),
                              onPressed: () =>
                                  Navigator.of(context)
                                      .pushNamed(AppRoutes.adminSuggestions),
                              icon: const Icon(
                                Icons.admin_panel_settings_outlined,
                              ),
                              label: Text(l10n.text('adminTools')),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, color: colors.primary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.text('aboutPreview'),
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(l10n.text('aboutDescription')),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          key: const Key('aboutButton'),
                          onPressed: () =>
                              Navigator.of(context).pushNamed(AppRoutes.about),
                          icon: const Icon(Icons.info_outline),
                          label: Text(l10n.text('openAbout')),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.policy_outlined, color: colors.primary),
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
                          key: const Key('privacyPolicyButton'),
                          onPressed: () =>
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.privacy),
                          icon: const Icon(Icons.privacy_tip_outlined),
                          label: Text(l10n.text('privacyPolicy')),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          key: const Key('termsButton'),
                          onPressed: () =>
                              Navigator.of(context).pushNamed(AppRoutes.terms),
                          icon: const Icon(Icons.gavel_outlined),
                          label: Text(l10n.text('termsOfService')),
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
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.controller});

  final AuthController controller;

  Future<void> _signIn(BuildContext context) async {
    final signedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => EmailAuthScreen(controller: controller),
      ),
    );
    if (!context.mounted || signedIn != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).text('authSignedIn')),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final signedOut = await controller.signOut();
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.text(signedOut ? 'authSignOutSuccess' : 'authSignOutFailed'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final account = controller.account;
            final unconfigured = controller.status == AuthStatus.unconfigured;
            final unavailable = controller.status == AuthStatus.unavailable;
            return Column(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: colors.surface,
                  child: Icon(
                    account == null
                        ? Icons.person_outline
                        : Icons.verified_user_outlined,
                    size: 36,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.text(account == null ? 'guestMode' : 'authSignedIn'),
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (account != null && account.email.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(account.email, textAlign: TextAlign.center),
                ],
                const SizedBox(height: 8),
                Text(
                  l10n.text(
                    account != null
                        ? 'authAccountSyncNotice'
                        : unconfigured
                        ? 'accountNotConfiguredDescription'
                        : unavailable
                        ? 'accountUnavailableDescription'
                        : 'guestDescription',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                if (account != null)
                  OutlinedButton.icon(
                    key: const Key('signOutButton'),
                    onPressed: controller.isBusy
                        ? null
                        : () => _signOut(context),
                    icon: const Icon(Icons.logout),
                    label: Text(l10n.text('authSignOut')),
                  )
                else
                  FilledButton.icon(
                    key: const Key('signInButton'),
                    onPressed: unconfigured || unavailable || controller.isBusy
                        ? null
                        : () => _signIn(context),
                    icon: const Icon(Icons.login),
                    label: Text(
                      l10n.text(
                        unconfigured
                            ? 'accountNotConfigured'
                            : unavailable
                            ? 'authServiceUnavailable'
                            : 'accountSignIn',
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
