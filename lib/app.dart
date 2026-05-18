import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/core/l10n/generated/app_localizations.dart';
import 'package:wanderly/core/navigation/app_router.dart';
import 'package:wanderly/core/providers/locale_provider.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';

class WanderlyApp extends ConsumerWidget {
  const WanderlyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      title: 'Wanderly',
      debugShowCheckedModeBanner: false,
      theme: StitchTheme.light,
      routerConfig: router,
      // ── Locale ────────────────────────────────────────────────────────────
      locale: locale, // null = system locale
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}
