import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/app.dart';
import 'package:harvest_haven_mobile/core/di/injection.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/router/app_router.dart';
import 'package:harvest_haven_mobile/core/widgets/bottom_nav_bar.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/forgot_password_cubit.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/dashboard_summary.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/analytics_cubit.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/home_cubit.dart';
import 'package:harvest_haven_mobile/features/home/presentation/pages/analytics_page.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:harvest_haven_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:harvest_haven_mobile/features/messages/presentation/pages/chat_page.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/bloc/savings_bloc.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/pages/savings_page.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/pages/withdrawals_page.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/pages/change_account_password_page.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/bloc/targets_bloc.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/pages/new_target_page.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/pages/target_created_page.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/pages/targets_page.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/pages/history_page.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/pages/transaction_report_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockSignIn signIn;
  late MockSignUp signUp;
  late MockRequestResetCode requestResetCode;
  late MockVerifyResetCode verifyResetCode;
  late MockChangePassword changePassword;
  late MockGetDashboard getDashboard;
  late MockGetHomeAnalytics getHomeAnalytics;
  late MockGetSavings getSavings;
  late MockGetWithdrawals getWithdrawals;
  late MockGetTransactions getTransactions;
  late MockGetHistory getHistory;
  late MockGetTargets getTargets;
  late MockCreateTarget createTarget;
  late MockSaveTargetDraft saveTargetDraft;
  late MockGetMessages getMessages;
  late MockSendMessage sendMessage;
  late MockGetNotifications getNotifications;
  late MockGetProfile getProfile;
  late MockUpdateAvatar updateAvatar;
  late MockChangeAccountPassword changeAccountPassword;

  setUpAll(() {
    registerFallbackValue(
      const TargetDraftParams(
        name: '',
        targetAmount: 0,
        category: TargetCategory.general,
      ),
    );
  });

  const sampleAnalytics = HomeAnalytics(
    totalSavingThisMonth: 5300000,
    balance: 1000,
    selectedMonth: 'Apr',
    unreadNotifications: 3,
    balanceSeries: [
      MonthlyBalancePoint(month: 'Jan', low: 25, mid: 45, high: 65),
      MonthlyBalancePoint(month: 'Apr', low: 22, mid: 45, high: 72),
    ],
    monthlySavings: [
      MonthlySavingPoint(month: 'JAN', amount: 370),
      MonthlySavingPoint(month: 'APR', amount: 305),
    ],
  );

  setUp(() async {
    await sl.reset();
    signIn = MockSignIn();
    signUp = MockSignUp();
    requestResetCode = MockRequestResetCode();
    verifyResetCode = MockVerifyResetCode();
    changePassword = MockChangePassword();
    getDashboard = MockGetDashboard();
    getHomeAnalytics = MockGetHomeAnalytics();
    getSavings = MockGetSavings();
    getWithdrawals = MockGetWithdrawals();
    getTransactions = MockGetTransactions();
    getHistory = MockGetHistory();
    getTargets = MockGetTargets();
    createTarget = MockCreateTarget();
    saveTargetDraft = MockSaveTargetDraft();
    getMessages = MockGetMessages();
    sendMessage = MockSendMessage();
    getNotifications = MockGetNotifications();
    getProfile = MockGetProfile();
    updateAvatar = MockUpdateAvatar();
    changeAccountPassword = MockChangeAccountPassword();

    sl.registerFactory<AuthBloc>(() => AuthBloc(signIn: signIn));
    sl.registerFactory<SignUpCubit>(() => SignUpCubit(signUp: signUp));
    sl.registerFactory<ForgotPasswordCubit>(
      () => ForgotPasswordCubit(
        requestResetCode: requestResetCode,
        verifyResetCode: verifyResetCode,
        changePassword: changePassword,
      ),
    );
    sl.registerFactory<HomeCubit>(() => HomeCubit(getDashboard: getDashboard));
    sl.registerFactory<AnalyticsCubit>(
      () => AnalyticsCubit(getHomeAnalytics: getHomeAnalytics),
    );
    sl.registerFactory<SavingsBloc>(
      () => SavingsBloc(
        getSavings: getSavings,
        getWithdrawals: getWithdrawals,
      ),
    );
    sl.registerFactory<TransactionsBloc>(
      () => TransactionsBloc(
        getTransactions: getTransactions,
        getHistory: getHistory,
      ),
    );
    sl.registerFactory<TargetsBloc>(
      () => TargetsBloc(
        getTargets: getTargets,
        createTarget: createTarget,
        saveTargetDraft: saveTargetDraft,
      ),
    );
    sl.registerFactory<MessagesBloc>(
      () => MessagesBloc(
        getMessages: getMessages,
        sendMessage: sendMessage,
      ),
    );
    sl.registerFactory<NotificationsBloc>(
      () => NotificationsBloc(getNotifications: getNotifications),
    );
    sl.registerFactory<SettingsBloc>(
      () => SettingsBloc(
        getProfile: getProfile,
        updateAvatar: updateAvatar,
        changeAccountPassword: changeAccountPassword,
      ),
    );

    when(() => getDashboard()).thenAnswer(
      (_) async => const Right<Failure, DashboardSummary>(sampleDashboard),
    );
    when(() => getHomeAnalytics()).thenAnswer(
      (_) async => const Right<Failure, HomeAnalytics>(sampleAnalytics),
    );
    when(() => getSavings()).thenAnswer(
      (_) async => Right<Failure, SavingsLedger>(
        SavingsLedger(
          totalAmount: 3200000,
          unreadNotifications: 3,
          entries: [
            SavingEntry(id: '1', date: DateTime(2026, 10, 4), amount: 500000),
          ],
        ),
      ),
    );
    when(() => getWithdrawals()).thenAnswer(
      (_) async => Right<Failure, SavingsLedger>(
        SavingsLedger(
          totalAmount: 20350000,
          unreadNotifications: 3,
          entries: [
            SavingEntry(id: '1', date: DateTime(2026, 10, 4), amount: 500000),
          ],
        ),
      ),
    );
    when(() => getTransactions()).thenAnswer(
      (_) async => const Right<Failure, TransactionReport>(
        TransactionReport(
          unreadNotifications: 3,
          entries: [
            TransactionEntry(
              id: '1',
              type: TransactionType.withdrawal,
              title: 'Withdraw',
              subtitle: 'Successfully',
              amount: 3000280,
              dateGroup: 'Today',
            ),
          ],
        ),
      ),
    );
    when(() => getHistory(HistoryPeriod.monthly)).thenAnswer(
      (_) async => const Right<Failure, List<MonthSummary>>([
        MonthSummary(
          id: 'oct-2026',
          periodLabel: 'October',
          asOfDate: '30/11/2026',
          totalCollected: 500000,
          totalWithdrawn: 20000,
          charges: 3000,
          closingBalance: 487000,
        ),
      ]),
    );
    when(() => getTargets()).thenAnswer(
      (_) async => const Right<Failure, TargetsOverview>(
        TargetsOverview(
          unreadNotifications: 3,
          targets: [
            SavingsTarget(
              id: 't-1',
              name: 'School Fees 2025',
              savedAmount: 2800,
              targetAmount: 3500,
              category: TargetCategory.education,
            ),
          ],
        ),
      ),
    );
    when(() => createTarget(any())).thenAnswer(
      (_) async => const Right<Failure, SavingsTarget>(
        SavingsTarget(
          id: 't-2',
          name: 'School fee',
          savedAmount: 0,
          targetAmount: 4500,
          category: TargetCategory.emergency,
          isPriority: true,
        ),
      ),
    );
    when(() => getMessages()).thenAnswer(
      (_) async => const Right<Failure, ChatThread>(
        ChatThread(
          unreadNotifications: 3,
          messages: [
            ChatMessage(
              id: 'm-1',
              text: 'Account number: AMT001 Confirmed',
              isFromMe: false,
              dateLabel: '8/10/2018',
            ),
          ],
        ),
      ),
    );
    when(() => sendMessage('Thanks!')).thenAnswer(
      (_) async => const Right<Failure, ChatMessage>(
        ChatMessage(
          id: 'm-2',
          text: 'Thanks!',
          isFromMe: true,
          dateLabel: 'Today',
        ),
      ),
    );
    when(() => getNotifications()).thenAnswer(
      (_) async => const Right<Failure, List<AppNotification>>([
        AppNotification(
          id: 'n-1',
          category: NotificationCategory.saving,
          title: 'Saving',
          body: 'Thanks for working with us.',
          dateLabel: 'Today',
        ),
      ]),
    );
    when(() => getProfile()).thenAnswer(
      (_) async => const Right<Failure, Profile>(
        Profile(
          customerId: 'AMT0989',
          fullName: 'Mutebi Kennedy',
          avatarId: 'preset_green',
        ),
      ),
    );
    when(
      () => changeAccountPassword(
        currentPassword: '123456',
        newPassword: 'newpass123',
        confirmPassword: 'newpass123',
      ),
    ).thenAnswer((_) async => const Right<Failure, Unit>(unit));
  });

  tearDown(() => sl.reset());

  Future<void> pumpRouterApp(
    WidgetTester tester, {
    String initialLocation = AppRoutes.onboarding,
  }) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final router = createAppRouter(initialLocation: initialLocation);
    addTearDown(router.dispose);
    await tester.pumpWidget(TwezimbeApp(router: router));
    await tester.pumpAndSettle();
  }

  testWidgets('navigates from onboarding to sign in and into home shell',
      (tester) async {
    const sampleUser = User(
      id: 'AMT0989',
      username: 'kennedy',
      fullName: 'Mutebi Kennedy',
    );
    when(() => signIn(username: 'kennedy', password: '123456')).thenAnswer(
      (_) async => const Right<Failure, User>(sampleUser),
    );

    await pumpRouterApp(tester);
    expect(find.text('Twezimbe Development Group'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'kennedy');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.widgetWithText(InkWell, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNavBar), findsOneWidget);
    expect(find.text('UGX 484,010'), findsOneWidget);
  });

  testWidgets('preserves bottom nav bar across Home branch sub-routes',
      (tester) async {
    await pumpRouterApp(tester, initialLocation: AppRoutes.home);

    expect(find.byType(AppBottomNavBar), findsOneWidget);

    final viewSavings = find.text('View savings');
    await tester.ensureVisible(viewSavings);
    await tester.tap(viewSavings);
    await tester.pumpAndSettle();

    // Savings route is pushed inside Branch 0; bottom bar stays visible.
    expect(find.byType(SavingsPage), findsOneWidget);
    expect(find.text('UGX 3,200,000'), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);

    // Back to Home and open Withdrawals inside Branch 0.
    await tester.tap(find.byKey(const Key('page_header_back')));
    await tester.pumpAndSettle();
    final viewWithdrawals = find.text('View withdrawals');
    await tester.ensureVisible(viewWithdrawals);
    await tester.tap(viewWithdrawals);
    await tester.pumpAndSettle();

    expect(find.byType(WithdrawalsPage), findsOneWidget);
    expect(find.text('UGX 20,350,000'), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);

    // Switching tabs works while on a sub-route.
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.text('Mutebi Kennedy'), findsOneWidget);
  });

  testWidgets(
      'navigates from Home monthly card to Analytics while keeping bottom nav bar',
      (tester) async {
    await pumpRouterApp(tester, initialLocation: AppRoutes.home);

    final thisMonth = find.byKey(const Key('metric_this_month'));
    await tester.ensureVisible(thisMonth);
    await tester.tap(thisMonth);
    await tester.pumpAndSettle();

    expect(find.byType(AnalyticsPage), findsOneWidget);
    expect(find.text('UGX 5,300,000'), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);
  });

  testWidgets(
      'navigates from Home View report to TransactionReport and History keeping bottom nav',
      (tester) async {
    await pumpRouterApp(tester, initialLocation: AppRoutes.home);

    await tester.tap(find.text('View report'));
    await tester.pumpAndSettle();

    expect(find.byType(TransactionReportPage), findsOneWidget);
    expect(find.text('UGX 3,000,280'), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.byType(HistoryPage), findsOneWidget);
    expect(find.text('October'), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);
  });

  testWidgets(
      'completes Targets -> New Target -> Target Created -> Targets flow with bottom nav',
      (tester) async {
    await pumpRouterApp(tester, initialLocation: AppRoutes.home);

    await tester.tap(find.byIcon(Icons.add_task_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(TargetsPage), findsOneWidget);
    expect(find.text('School Fees 2025'), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);

    await tester.tap(find.text('New Savings Target'));
    await tester.pumpAndSettle();
    expect(find.byType(NewTargetPage), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('target_name_field')),
      'School fee',
    );
    final createBtn = find.text('Create Savings Target');
    await tester.ensureVisible(createBtn);
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(find.byType(TargetCreatedPage), findsOneWidget);
    expect(find.text('School fee target has been set'), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    expect(find.byType(TargetsPage), findsOneWidget);
    expect(find.text('School fee'), findsOneWidget);
  });

  testWidgets(
      'navigates to Messages chat tab and Notifications -> Savings keeping bottom nav',
      (tester) async {
    await pumpRouterApp(tester, initialLocation: AppRoutes.home);

    await tester.tap(find.byIcon(Icons.mail_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(ChatPage), findsOneWidget);
    expect(find.text('Talk to us'), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);

    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsPage), findsOneWidget);
    expect(find.text('Saving'), findsOneWidget);

    await tester.tap(find.byKey(const Key('notification_tile_n-1')));
    await tester.pumpAndSettle();

    expect(find.byType(SavingsPage), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);
  });

  testWidgets(
      'navigates Settings -> Change password -> Settings keeping Setting tab active',
      (tester) async {
    await pumpRouterApp(tester, initialLocation: AppRoutes.home);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.text('AMT0989'), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings_password_tile')));
    await tester.pumpAndSettle();

    expect(find.byType(ChangeAccountPasswordPage), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);
    expect(find.text('Setting'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('recent_password_field')),
      '123456',
    );
    await tester.enterText(
      find.byKey(const Key('new_password_field')),
      'newpass123',
    );
    await tester.enterText(
      find.byKey(const Key('confirm_password_field')),
      'newpass123',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('change_account_password_submit')));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);
  });

  testWidgets('completes the 4-step forgot password flow and returns to Sign In',
      (tester) async {
    when(() => requestResetCode(userId: 'IM077', email: 'a@b.com'))
        .thenAnswer((_) async => const Right<Failure, Unit>(unit));
    when(() => verifyResetCode(userId: 'IM077', code: '8422'))
        .thenAnswer((_) async => const Right<Failure, String>('reset-tok'));
    when(
      () => changePassword(
        resetToken: 'reset-tok',
        newPassword: 'newpassword',
        confirmPassword: 'newpassword',
      ),
    ).thenAnswer((_) async => const Right<Failure, Unit>(unit));

    await pumpRouterApp(tester, initialLocation: AppRoutes.signIn);

    await tester.tap(find.text('Forgot your password ?'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot password'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'IM077');
    await tester.enterText(find.byType(TextFormField).at(1), 'a@b.com');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.text('Type a code'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, '8422');
    await tester.tap(find.text('Change Password'));
    await tester.pumpAndSettle();

    expect(find.text('Type your new password'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'newpassword');
    await tester.enterText(find.byType(TextFormField).at(1), 'newpassword');
    await tester.tap(find.text('Change Password'));
    await tester.pumpAndSettle();

    expect(find.text('Change password successfully!'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
  });
}
