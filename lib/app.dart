import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:harvest_haven_mobile/core/di/injection.dart';
import 'package:harvest_haven_mobile/core/network/auth_session_events.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/router/app_router.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/unread_count_cubit.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/profile_avatar_cubit.dart';

class TwezimbeApp extends StatefulWidget {
  const TwezimbeApp({
    super.key,
    this.router,
    this.sessionEvents,
    this.realtimeService,
    this.unreadCountCubit,
    this.profileAvatarCubit,
  });

  /// Optional router override for tests.
  final GoRouter? router;

  /// Optional session events override for tests.
  final AuthSessionEvents? sessionEvents;

  /// Optional realtime service override for tests.
  final RealtimeService? realtimeService;

  /// Optional unread count cubit override for tests.
  final UnreadCountCubit? unreadCountCubit;

  /// Optional profile avatar cubit override for tests.
  final ProfileAvatarCubit? profileAvatarCubit;

  @override
  State<TwezimbeApp> createState() => _TwezimbeAppState();
}

class _TwezimbeAppState extends State<TwezimbeApp> with WidgetsBindingObserver {
  late final GoRouter _router = widget.router ?? createAppRouter();
  StreamSubscription<void>? _sessionSub;
  RealtimeService? _realtime;
  UnreadCountCubit? _unreadCountCubit;
  ProfileAvatarCubit? _profileAvatarCubit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _realtime = widget.realtimeService ??
        (sl.isRegistered<RealtimeService>() ? sl<RealtimeService>() : null);
    _unreadCountCubit = widget.unreadCountCubit ??
        (sl.isRegistered<UnreadCountCubit>() ? sl<UnreadCountCubit>() : null);
    _profileAvatarCubit = widget.profileAvatarCubit ??
        (sl.isRegistered<ProfileAvatarCubit>()
            ? sl<ProfileAvatarCubit>()
            : null);

    unawaited(_realtime?.start());

    final events = widget.sessionEvents ??
        (sl.isRegistered<AuthSessionEvents>() ? sl<AuthSessionEvents>() : null);
    _sessionSub = events?.onSessionExpired.listen((_) {
      unawaited(_realtime?.stop());
      _unreadCountCubit?.reset();
      _profileAvatarCubit?.reset();
      _router.go(AppRoutes.signIn);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_realtime?.onAppResumed());
      unawaited(_unreadCountCubit?.refresh());
      unawaited(_profileAvatarCubit?.refresh());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sessionSub?.cancel();
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Twezimbe',
      theme: AppTheme.light,
      routerConfig: _router,
    );
    final providers = <BlocProvider<dynamic>>[
      if (_unreadCountCubit != null)
        BlocProvider<UnreadCountCubit>.value(value: _unreadCountCubit!),
      if (_profileAvatarCubit != null)
        BlocProvider<ProfileAvatarCubit>.value(value: _profileAvatarCubit!),
    ];
    if (providers.isEmpty) return app;
    return MultiBlocProvider(
      providers: providers,
      child: app,
    );
  }
}
