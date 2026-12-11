
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:harvest_haven_mobile/core/router/app_router.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';

class TwezimbeApp extends StatefulWidget {
  const TwezimbeApp({super.key, this.router});

  /// Optional router override for tests.
  final GoRouter? router;

  @override
  State<TwezimbeApp> createState() => _TwezimbeAppState();
}

class _TwezimbeAppState extends State<TwezimbeApp> {
  late final GoRouter _router = widget.router ?? createAppRouter();

  @override
  void dispose() {
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Twezimbe',
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
