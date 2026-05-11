import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/core/navigation/app_router.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';

class WanderlyApp extends ConsumerWidget {
  const WanderlyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Wanderly',
      debugShowCheckedModeBanner: false,
      theme: StitchTheme.light,
      routerConfig: router,
    );
  }
}
