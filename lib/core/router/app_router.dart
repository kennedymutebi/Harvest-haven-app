import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:harvest_haven_mobile/core/di/injection.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/widgets/empty_view.dart';
import 'package:harvest_haven_mobile/core/widgets/page_header.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/logout.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/forgot_password_cubit.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/change_password_page.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/password_changed_page.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/sign_in_page.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/sign_up_page.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/verify_code_page.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/analytics_cubit.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/home_cubit.dart';
import 'package:harvest_haven_mobile/features/home/presentation/pages/analytics_page.dart';
import 'package:harvest_haven_mobile/features/home/presentation/pages/home_page.dart';
import 'package:harvest_haven_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:harvest_haven_mobile/features/messages/presentation/pages/chat_page.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:harvest_haven_mobile/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/bloc/savings_bloc.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/pages/savings_page.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/pages/withdrawals_page.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/pages/change_account_password_page.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/bloc/targets_bloc.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/pages/new_target_page.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/pages/target_created_page.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/pages/targets_page.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/pages/history_page.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/pages/transaction_report_page.dart';
import 'package:harvest_haven_mobile/shell/main_shell.dart';

/// Centralized route paths for the application.
class AppRoutes {
  AppRoutes._();

  // Onboarding & Auth
  static const onboarding = '/onboarding';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const terms = '/terms';
  static const forgotPassword = '/forgot-password';
  static const verifyCode = '/forgot-password/verify';
  static const changePassword = '/forgot-password/change';
  static const passwordChanged = '/forgot-password/done';

  // Branch 0: Home
  static const home = '/home';
  static const analytics = '/home/analytics';
  static const savings = '/home/savings';
  static const withdrawals = '/home/withdrawals';
  static const transactionReport = '/home/transactions';
  static const history = '/home/history';
  static const notifications = '/home/notifications';

  // Branch 1: Targets
  static const targets = '/targets';
  static const newTarget = '/targets/new';
  static const editTarget = '/targets/edit';
  static const targetCreated = '/targets/created';

  // Branch 2: Messages
  static const messages = '/messages';

  // Branch 3: Settings
  static const settings = '/settings';
  static const changeAccountPassword = '/settings/change-password';
}

/// Builds the application's [GoRouter] using [StatefulShellRoute.indexedStack]
/// so the 4 bottom navigation tabs remain visible across branch sub-screens.
GoRouter createAppRouter({String initialLocation = AppRoutes.onboarding}) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final forgotKey = GlobalKey<NavigatorState>(debugLabel: 'forgot_password');
  final homeKey = GlobalKey<NavigatorState>(debugLabel: 'branch_home');
  final targetsKey = GlobalKey<NavigatorState>(debugLabel: 'branch_targets');
  final targetsShellKey = GlobalKey<NavigatorState>(debugLabel: 'targets_shell');
  final messagesKey = GlobalKey<NavigatorState>(debugLabel: 'branch_messages');
  final settingsKey = GlobalKey<NavigatorState>(debugLabel: 'branch_settings');
  final settingsShellKey =
      GlobalKey<NavigatorState>(debugLabel: 'settings_shell');

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: [
      // ---------- Onboarding & Auth ----------
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => OnboardingPage(
          onNext: () => context.push(AppRoutes.signIn),
        ),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => BlocProvider<AuthBloc>(
          create: (_) => sl<AuthBloc>(),
          child: SignInPage(
            onSuccess: () => context.go(AppRoutes.home),
            onSignUp: () => context.push(AppRoutes.signUp),
            onForgotPassword: () => context.push(AppRoutes.forgotPassword),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => BlocProvider<SignUpCubit>(
          create: (_) => sl<SignUpCubit>(),
          child: SignUpPage(
            onSignIn: () => context.pop(),
            onTermsTap: () => context.push(AppRoutes.terms),
            onSuccess: () {
              final messenger = ScaffoldMessenger.of(context);
              context.pop();
              messenger.showSnackBar(
                const SnackBar(
                  content: Text('Account created. Please sign in.'),
                ),
              );
            },
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (context, state) => const _RoutePlaceholder(
          title: 'Terms and Conditions',
          message: 'Terms and Conditions coming soon',
          icon: Icons.description_outlined,
          standalone: true,
        ),
      ),

      // 4-step Forgot Password flow sharing ONE ForgotPasswordCubit.
      ShellRoute(
        navigatorKey: forgotKey,
        builder: (context, state, child) => BlocProvider<ForgotPasswordCubit>(
          create: (_) => sl<ForgotPasswordCubit>(),
          child: child,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.forgotPassword,
            builder: (context, state) => ForgotPasswordPage(
              onCodeSent: () => context.push(AppRoutes.verifyCode),
            ),
            routes: [
              GoRoute(
                path: 'verify',
                builder: (context, state) => VerifyCodePage(
                  onVerified: () => context.push(AppRoutes.changePassword),
                  onChangeContact: () => context.pop(),
                ),
              ),
              GoRoute(
                path: 'change',
                builder: (context, state) => ChangePasswordPage(
                  onChanged: () => context.push(AppRoutes.passwordChanged),
                ),
              ),
              GoRoute(
                path: 'done',
                builder: (context, state) => PasswordChangedPage(
                  onDone: () => context.go(AppRoutes.signIn),
                ),
              ),
            ],
          ),
        ],
      ),

      // ---------- Main 4-Tab Application Shell ----------
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            RouterShell(navigationShell: navigationShell),
        branches: [
          // Branch 0: Home
          StatefulShellBranch(
            navigatorKey: homeKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => BlocProvider<HomeCubit>(
                  create: (_) => sl<HomeCubit>()..load(),
                  child: HomePage(
                    onViewReport: () =>
                        context.push(AppRoutes.transactionReport),
                    onViewSavings: () => context.push(AppRoutes.savings),
                    onViewWithdrawals: () =>
                        context.push(AppRoutes.withdrawals),
                    onViewAnalytics: () => context.push(AppRoutes.analytics),
                    onBellTap: () => context.push(AppRoutes.notifications),
                    onAvatarTap: () => context.go(AppRoutes.settings),
                  ),
                ),
                routes: [
                  GoRoute(
                    path: 'analytics',
                    builder: (context, state) => BlocProvider<AnalyticsCubit>(
                      create: (_) => sl<AnalyticsCubit>()..load(),
                      child: AnalyticsPage(
                        onBack: () => context.pop(),
                        onBellTap: () => context.push(AppRoutes.notifications),
                        onAvatarTap: () => context.go(AppRoutes.settings),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'savings',
                    builder: (context, state) => BlocProvider<SavingsBloc>(
                      create: (_) =>
                          sl<SavingsBloc>()..add(const SavingsRequested()),
                      child: SavingsPage(
                        onBack: () => context.pop(),
                        onBellTap: () => context.push(AppRoutes.notifications),
                        onAvatarTap: () => context.go(AppRoutes.settings),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'withdrawals',
                    builder: (context, state) => BlocProvider<SavingsBloc>(
                      create: (_) =>
                          sl<SavingsBloc>()..add(const WithdrawalsRequested()),
                      child: WithdrawalsPage(
                        onBack: () => context.pop(),
                        onBellTap: () => context.push(AppRoutes.notifications),
                        onAvatarTap: () => context.go(AppRoutes.settings),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'transactions',
                    builder: (context, state) => BlocProvider<TransactionsBloc>(
                      create: (_) => sl<TransactionsBloc>()
                        ..add(const TransactionsRequested()),
                      child: TransactionReportPage(
                        onBack: () => context.pop(),
                        onBellTap: () => context.push(AppRoutes.notifications),
                        onAvatarTap: () => context.go(AppRoutes.settings),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'history',
                    builder: (context, state) => BlocProvider<TransactionsBloc>(
                      create: (_) => sl<TransactionsBloc>()
                        ..add(const HistoryRequested(HistoryPeriod.monthly)),
                      child: HistoryPage(onBack: () => context.pop()),
                    ),
                  ),
                  GoRoute(
                    path: 'notifications',
                    builder: (context, state) =>
                        BlocProvider<NotificationsBloc>(
                      create: (_) => sl<NotificationsBloc>()
                        ..add(const NotificationsRequested()),
                      child: NotificationsPage(
                        onBack: () => context.pop(),
                        onNotificationTap: (notification) {
                          switch (notification.category) {
                            case NotificationCategory.saving:
                              context.push(AppRoutes.savings);
                            case NotificationCategory.withdraw:
                              context.push(AppRoutes.withdrawals);
                            case NotificationCategory.finance:
                              context.push(AppRoutes.transactionReport);
                            case NotificationCategory.account:
                              context.go(AppRoutes.settings);
                            case NotificationCategory.alert:
                              if (notification.title
                                  .toLowerCase()
                                  .contains('reply')) {
                                context.go(AppRoutes.messages);
                              }
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Branch 1: Targets (shares one TargetsBloc across list/create/done)
          StatefulShellBranch(
            navigatorKey: targetsKey,
            routes: [
              ShellRoute(
                navigatorKey: targetsShellKey,
                builder: (context, state, child) => BlocProvider<TargetsBloc>(
                  create: (_) =>
                      sl<TargetsBloc>()..add(const TargetsRequested()),
                  child: child,
                ),
                routes: [
                  GoRoute(
                    path: AppRoutes.targets,
                    builder: (context, state) => TargetsPage(
                      onNewTarget: () => context.push(AppRoutes.newTarget),
                      onEditTarget: (target) => context.push(
                        AppRoutes.editTarget,
                        extra: target,
                      ),
                      onBellTap: () => context.push(AppRoutes.notifications),
                      onAvatarTap: () => context.go(AppRoutes.settings),
                    ),
                    routes: [
                      GoRoute(
                        path: 'new',
                        builder: (context, state) => NewTargetPage(
                          onClose: () => context.pop(),
                          onCreated: (name) => context.pushReplacement(
                            AppRoutes.targetCreated,
                            extra: name,
                          ),
                          onBellTap: () =>
                              context.push(AppRoutes.notifications),
                          onAvatarTap: () => context.go(AppRoutes.settings),
                        ),
                      ),
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => NewTargetPage(
                          existingTarget: state.extra as SavingsTarget?,
                          onClose: () => context.pop(),
                          onCreated: (_) => context.pop(),
                          onUpdated: () => context.pop(),
                          onBellTap: () =>
                              context.push(AppRoutes.notifications),
                          onAvatarTap: () => context.go(AppRoutes.settings),
                        ),
                      ),
                      GoRoute(
                        path: 'created',
                        builder: (context, state) => TargetCreatedPage(
                          targetName: (state.extra as String?) ?? 'Savings',
                          onClose: () => context.go(AppRoutes.targets),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // Branch 2: Messages
          StatefulShellBranch(
            navigatorKey: messagesKey,
            routes: [
              GoRoute(
                path: AppRoutes.messages,
                builder: (context, state) => BlocProvider<MessagesBloc>(
                  create: (_) =>
                      sl<MessagesBloc>()..add(const MessagesRequested()),
                  child: ChatPage(
                    onBack: () => context.go(AppRoutes.home),
                    onBellTap: () => context.push(AppRoutes.notifications),
                    onAvatarTap: () => context.go(AppRoutes.settings),
                  ),
                ),
              ),
            ],
          ),

          // Branch 3: Settings (shares one SettingsBloc across Profile & Change Password)
          StatefulShellBranch(
            navigatorKey: settingsKey,
            routes: [
              ShellRoute(
                navigatorKey: settingsShellKey,
                builder: (context, state, child) => BlocProvider<SettingsBloc>(
                  create: (_) =>
                      sl<SettingsBloc>()..add(const SettingsRequested()),
                  child: child,
                ),
                routes: [
                  GoRoute(
                    path: AppRoutes.settings,
                    builder: (context, state) => SettingsPage(
                      onBack: () => context.go(AppRoutes.home),
                      onChangePassword: () =>
                          context.push(AppRoutes.changeAccountPassword),
                      onSignOut: () async {
                        if (sl.isRegistered<Logout>()) {
                          await sl<Logout>()();
                        }
                        if (context.mounted) {
                          context.go(AppRoutes.signIn);
                        }
                      },
                    ),
                    routes: [
                      GoRoute(
                        path: 'change-password',
                        builder: (context, state) => ChangeAccountPasswordPage(
                          onBack: () => context.pop(),
                          onChanged: () => context.pop(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _RoutePlaceholder extends StatelessWidget {
  const _RoutePlaceholder({
    required this.title,
    required this.message,
    required this.icon,
    this.standalone = false,
  });

  final String title;
  final String message;
  final IconData icon;
  final bool standalone;

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.s24,
              AppDimens.s16,
              AppDimens.s24,
              AppDimens.s8,
            ),
            child: PageHeader(title: title),
          ),
          Expanded(child: EmptyView(icon: icon, message: message)),
        ],
      ),
    );
    return standalone ? Scaffold(body: content) : content;
  }
}
