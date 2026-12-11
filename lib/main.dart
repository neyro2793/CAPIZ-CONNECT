import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/localization/app_localizations.dart';
import 'core/navigation/app_routes.dart';
import 'core/services/app_preferences.dart';
import 'core/services/app_usage_store.dart';
import 'core/splash_screen.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/data/auth_storage_factory.dart';
import 'features/auth/data/supabase_auth_gateway.dart';
import 'features/directory/data/directory_store.dart';
import 'features/directory/directory_screen.dart';
import 'features/directory/models/directory_contact.dart';
import 'features/geography/area_directory_screen.dart';
import 'features/jobs/jobs_screen.dart';
import 'features/legal/legal_screens.dart';
import 'features/navigation/app_shell.dart';
import 'features/nearby/nearby_screen.dart';
import 'features/profile/about_screen.dart';
import 'features/suggestions/admin_suggestions_screen.dart';
import 'features/suggestions/data/published_content_cache.dart';
import 'features/suggestions/data/published_content_store.dart';
import 'features/suggestions/data/suggestion_repository.dart';
import 'features/suggestions/data/suggestion_store.dart';
import 'features/suggestions/models/content_suggestion.dart';
import 'features/suggestions/suggestion_form_screen.dart';
import 'features/suggestions/suggestions_screen.dart';
import 'features/transport/transport_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final startupStarted = DateTime.now();
  runApp(const CapizConnectSplashApp());

  final preferences = await AppPreferences.load();
  final suggestionStore = await SuggestionStore.load();
  final usageStore = await AppUsageStore.load();
  await usageStore.recordAppOpen();
  var authController = AuthController.unconfigured();
  SuggestionRepository? suggestionRepository;
  try {
    final config = SupabaseConfig.fromEnvironment();
    if (config != null) {
      await Supabase.initialize(
        url: config.url,
        publishableKey: config.publishableKey,
        debug: false,
        authOptions: FlutterAuthClientOptions(
          localStorage: createAuthStorage(),
          detectSessionInUri: false,
        ),
      );
      authController = AuthController(
        gateway: SupabaseAuthGateway(Supabase.instance.client.auth),
      );
      suggestionRepository = SupabaseSuggestionRepository(
        Supabase.instance.client,
      );
    }
  } on Object {
    authController = AuthController.unavailable();
  }
  final publishedContentCache = await PublishedContentCache.load();
  final contentStore = PublishedContentStore(
    repository: suggestionRepository,
    cache: publishedContentCache,
  );
  await contentStore.refresh().timeout(
    const Duration(seconds: 5),
    onTimeout: () => false,
  );
  final directoryStore = await DirectoryStore.load(
    contacts: contentStore.contacts,
  );

  const minimumSplashDuration = Duration(milliseconds: 1100);
  final remainingSplash =
      minimumSplashDuration - DateTime.now().difference(startupStarted);
  if (remainingSplash > Duration.zero) {
    await Future<void>.delayed(remainingSplash);
  }
  runApp(
    CapizConnectApp(
      preferences: preferences,
      directoryStore: directoryStore,
      usageStore: usageStore,
      authController: authController,
      suggestionStore: suggestionStore,
      suggestionRepository: suggestionRepository,
      contentStore: contentStore,
    ),
  );
}

class CapizConnectApp extends StatefulWidget {
  const CapizConnectApp({
    required this.preferences,
    required this.directoryStore,
    required this.usageStore,
    required this.authController,
    required this.suggestionStore,
    required this.contentStore,
    this.suggestionRepository,
    super.key,
  });

  final AppPreferences preferences;
  final DirectoryStore directoryStore;
  final AppUsageStore usageStore;
  final AuthController authController;
  final SuggestionStore suggestionStore;
  final SuggestionRepository? suggestionRepository;
  final PublishedContentStore contentStore;

  @override
  State<CapizConnectApp> createState() => _CapizConnectAppState();
}

class _CapizConnectAppState extends State<CapizConnectApp> {
  late ThemeMode _themeMode;
  late AppColorPalette _colorPalette;
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.preferences.themeMode;
    _colorPalette = widget.preferences.colorPalette;
    _locale = widget.preferences.locale;
  }

  @override
  void dispose() {
    widget.usageStore.dispose();
    widget.authController.dispose();
    widget.suggestionStore.dispose();
    widget.contentStore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CAPIZ CONNECT',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.forPalette(_colorPalette, Brightness.light),
      darkTheme: AppTheme.forPalette(_colorPalette, Brightness.dark),
      themeMode: _themeMode,
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      builder: (context, child) {
        final platformBrightness = MediaQuery.platformBrightnessOf(context);
        final brightness = switch (_themeMode) {
          ThemeMode.dark => Brightness.dark,
          ThemeMode.light => Brightness.light,
          ThemeMode.system => platformBrightness,
        };
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.systemOverlayStyle(brightness),
          child: child ?? const SizedBox.shrink(),
        );
      },
      routes: {
        AppRoutes.home: (context) => AppShell(
          themeMode: _themeMode,
          colorPalette: _colorPalette,
          locale: _locale,
          directoryStore: widget.directoryStore,
          usageStore: widget.usageStore,
          authController: widget.authController,
          suggestionStore: widget.suggestionStore,
          suggestionRepository: widget.suggestionRepository,
          contentStore: widget.contentStore,
          onThemeModeChanged: (value) {
            setState(() => _themeMode = value);
            unawaited(widget.preferences.setThemeMode(value));
          },
          onColorPaletteChanged: (value) {
            setState(() => _colorPalette = value);
            unawaited(widget.preferences.setColorPalette(value));
          },
          onLocaleChanged: (value) {
            setState(() => _locale = value);
            unawaited(widget.preferences.setLocale(value));
          },
        ),
        AppRoutes.directory: (context) {
          final arguments = ModalRoute.of(context)?.settings.arguments;
          return DirectoryScreen(
            store: widget.directoryStore,
            initialRequest: arguments is DirectorySearchRequest
                ? arguments
                : const DirectorySearchRequest(),
          );
        },
        AppRoutes.nearby: (context) {
          final arguments = ModalRoute.of(context)?.settings.arguments;
          return NearbyScreen(
            directoryStore: widget.directoryStore,
            usageStore: widget.usageStore,
            contentStore: widget.contentStore,
            initialAreaId: arguments is String ? arguments : null,
          );
        },
        AppRoutes.transport: (context) => TransportScreen(
          options: widget.contentStore.options,
          directoryStore: widget.directoryStore,
        ),
        AppRoutes.suggest: (context) {
          final arguments = ModalRoute.of(context)?.settings.arguments;
          return SuggestionFormScreen(
            store: widget.suggestionStore,
            authController: widget.authController,
            repository: widget.suggestionRepository,
            request: arguments is SuggestionRequest
                ? arguments
                : const SuggestionRequest(),
          );
        },
        AppRoutes.suggestions: (context) => SuggestionsScreen(
          store: widget.suggestionStore,
          authController: widget.authController,
          repository: widget.suggestionRepository,
        ),
        AppRoutes.adminSuggestions: (context) => AdminSuggestionsScreen(
          repository: widget.suggestionRepository,
          authController: widget.authController,
          contentStore: widget.contentStore,
          directoryStore: widget.directoryStore,
          usageStore: widget.usageStore,
        ),
        AppRoutes.about: (context) => const AboutScreen(),
        AppRoutes.privacy: (context) => const PrivacyPolicyScreen(),
        AppRoutes.terms: (context) => const TermsOfServiceScreen(),
        AppRoutes.jobs: (context) => const JobsScreen(),
        AppRoutes.barangay: (context) => AreaDirectoryScreen(
          directoryStore: widget.directoryStore,
          contentStore: widget.contentStore,
          barangayMode: true,
        ),
      },
    );
  }
}
