import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/di/injection.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';

/// Compact Live / Syncing / Offline pill showing WebSocket connection state.
///
/// Automatically hides itself when [RealtimeService] is disabled (e.g. fake-API
/// mode or isolated widget tests) unless an explicit [realtimeService] is passed.
class LiveStatusBadge extends StatelessWidget {
  const LiveStatusBadge({super.key, this.realtimeService});

  final RealtimeService? realtimeService;

  RealtimeService? _resolveService() {
    if (realtimeService != null) return realtimeService;
    if (sl.isRegistered<RealtimeService>()) {
      final svc = sl<RealtimeService>();
      if (svc.isEnabled) return svc;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final svc = _resolveService();
    if (svc == null) return const SizedBox.shrink();

    return StreamBuilder<RealtimeConnectionStatus>(
      stream: svc.statusStream,
      initialData: svc.status,
      builder: (context, snapshot) {
        final status = snapshot.data ?? svc.status;
        final (label, dotColor, bgColor) = switch (status) {
          RealtimeConnectionStatus.connected => (
              'Live',
              AppColors.primaryDeep,
              AppColors.primaryLight,
            ),
          RealtimeConnectionStatus.connecting => (
              'Sync',
              AppColors.warning,
              AppColors.warning.withValues(alpha: 0.14),
            ),
          RealtimeConnectionStatus.disconnected => (
              'Offline',
              AppColors.danger,
              AppColors.danger.withValues(alpha: 0.12),
            ),
        };

        return Semantics(
          label: 'Connection status: $label',
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Container(
              key: const Key('live_status_badge'),
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: dotColor,
                    height: 1.1,
                  ),
                ),
              ],
            ),
            ),
          ),
        );
      },
    );
  }
}
