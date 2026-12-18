import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:harvest_haven_mobile/core/config/env.dart';
import 'package:harvest_haven_mobile/core/network/auth_session_events.dart';
import 'package:harvest_haven_mobile/core/network/dio_client.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/storage/secure_storage.dart';
import 'package:harvest_haven_mobile/features/auth/data/datasources/auth_fake_datasource.dart';
import 'package:harvest_haven_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:harvest_haven_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/change_password.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/logout.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/request_reset_code.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/sign_in.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/sign_up.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/verify_reset_code.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/forgot_password_cubit.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:harvest_haven_mobile/features/home/data/datasources/home_fake_datasource.dart';
import 'package:harvest_haven_mobile/features/home/data/datasources/home_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/home/data/repositories/home_repository_impl.dart';
import 'package:harvest_haven_mobile/features/home/domain/repositories/home_repository.dart';
import 'package:harvest_haven_mobile/features/home/domain/usecases/get_dashboard.dart';
import 'package:harvest_haven_mobile/features/home/domain/usecases/get_home_analytics.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/analytics_cubit.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/home_cubit.dart';
import 'package:harvest_haven_mobile/features/messages/data/datasources/messages_fake_datasource.dart';
import 'package:harvest_haven_mobile/features/messages/data/datasources/messages_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/messages/data/repositories/messages_repository_impl.dart';
import 'package:harvest_haven_mobile/features/messages/domain/repositories/messages_repository.dart';
import 'package:harvest_haven_mobile/features/messages/domain/usecases/get_messages.dart';
import 'package:harvest_haven_mobile/features/messages/domain/usecases/mark_messages_read.dart';
import 'package:harvest_haven_mobile/features/messages/domain/usecases/send_message.dart';
import 'package:harvest_haven_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:harvest_haven_mobile/features/notifications/data/datasources/notifications_fake_datasource.dart';
import 'package:harvest_haven_mobile/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/get_notifications.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/get_unread_notification_count.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/mark_all_notifications_read.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/mark_notification_read.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/unread_count_cubit.dart';
import 'package:harvest_haven_mobile/features/savings/data/datasources/savings_fake_datasource.dart';
import 'package:harvest_haven_mobile/features/savings/data/datasources/savings_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/savings/data/repositories/savings_repository_impl.dart';
import 'package:harvest_haven_mobile/features/savings/domain/repositories/savings_repository.dart';
import 'package:harvest_haven_mobile/features/savings/domain/usecases/get_savings.dart';
import 'package:harvest_haven_mobile/features/savings/domain/usecases/get_withdrawals.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/bloc/savings_bloc.dart';
import 'package:harvest_haven_mobile/features/settings/data/datasources/settings_fake_datasource.dart';
import 'package:harvest_haven_mobile/features/settings/data/datasources/settings_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:harvest_haven_mobile/features/settings/domain/repositories/settings_repository.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/change_account_password.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/get_profile.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/update_avatar.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/update_language.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/upload_profile_photo.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/profile_avatar_cubit.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:harvest_haven_mobile/features/targets/data/datasources/targets_fake_datasource.dart';
import 'package:harvest_haven_mobile/features/targets/data/datasources/targets_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/targets/data/repositories/targets_repository_impl.dart';
import 'package:harvest_haven_mobile/features/targets/domain/repositories/targets_repository.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/create_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/delete_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/get_targets.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/save_target_draft.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/update_target.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/bloc/targets_bloc.dart';
import 'package:harvest_haven_mobile/features/transactions/data/datasources/transactions_fake_datasource.dart';
import 'package:harvest_haven_mobile/features/transactions/data/datasources/transactions_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/transactions/data/repositories/transactions_repository_impl.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/usecases/get_history.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/usecases/get_transactions.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/bloc/transactions_bloc.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // core
  sl.registerLazySingleton<SecureStore>(() => SecureStore());
  sl.registerLazySingleton<AuthSessionEvents>(() => AuthSessionEvents());
  sl.registerLazySingleton<Dio>(
    () => buildDio(
      sl<SecureStore>(),
      sessionEvents: sl<AuthSessionEvents>(),
    ),
  );
  sl.registerLazySingleton<RealtimeService>(
    () => RealtimeService(
      store: sl<SecureStore>(),
      dio: sl<Dio>(),
      sessionEvents: sl<AuthSessionEvents>(),
    ),
  );

  // ---------- auth ----------
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => Env.useFakeApi
        ? AuthFakeDataSource()
        : AuthRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remote: sl<AuthRemoteDataSource>(),
      store: sl<SecureStore>(),
      realtimeService: sl<RealtimeService>(),
      unreadCountCubit: sl<UnreadCountCubit>(),
      profileAvatarCubit: sl<ProfileAvatarCubit>(),
    ),
  );
  sl.registerLazySingleton<SignIn>(() => SignIn(sl<AuthRepository>()));
  sl.registerLazySingleton<SignUp>(() => SignUp(sl<AuthRepository>()));
  sl.registerLazySingleton<RequestResetCode>(
      () => RequestResetCode(sl<AuthRepository>()));
  sl.registerLazySingleton<VerifyResetCode>(
      () => VerifyResetCode(sl<AuthRepository>()));
  sl.registerLazySingleton<ChangePassword>(
      () => ChangePassword(sl<AuthRepository>()));
  sl.registerLazySingleton<Logout>(() => Logout(sl<AuthRepository>()));
  sl.registerFactory<AuthBloc>(() => AuthBloc(signIn: sl<SignIn>()));
  sl.registerFactory<SignUpCubit>(() => SignUpCubit(signUp: sl<SignUp>()));
  sl.registerFactory<ForgotPasswordCubit>(
    () => ForgotPasswordCubit(
      requestResetCode: sl<RequestResetCode>(),
      verifyResetCode: sl<VerifyResetCode>(),
      changePassword: sl<ChangePassword>(),
    ),
  );

  // ---------- home ----------
  sl.registerLazySingleton<HomeRemoteDataSource>(
    () => Env.useFakeApi
        ? HomeFakeDataSource(
            targetsSource:
                sl<TargetsRemoteDataSource>() as TargetsFakeDataSource,
          )
        : HomeRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(remote: sl<HomeRemoteDataSource>()),
  );
  sl.registerLazySingleton<GetDashboard>(
      () => GetDashboard(sl<HomeRepository>()));
  sl.registerLazySingleton<GetHomeAnalytics>(
      () => GetHomeAnalytics(sl<HomeRepository>()));
  sl.registerFactory<HomeCubit>(
    () => HomeCubit(
      getDashboard: sl<GetDashboard>(),
      realtimeService: sl<RealtimeService>(),
    ),
  );
  sl.registerFactory<AnalyticsCubit>(
    () => AnalyticsCubit(
      getHomeAnalytics: sl<GetHomeAnalytics>(),
      realtimeService: sl<RealtimeService>(),
    ),
  );

  // ---------- savings ----------
  sl.registerLazySingleton<SavingsRemoteDataSource>(
    () => Env.useFakeApi
        ? SavingsFakeDataSource()
        : SavingsRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<SavingsRepository>(
    () => SavingsRepositoryImpl(remote: sl<SavingsRemoteDataSource>()),
  );
  sl.registerLazySingleton<GetSavings>(
      () => GetSavings(sl<SavingsRepository>()));
  sl.registerLazySingleton<GetWithdrawals>(
      () => GetWithdrawals(sl<SavingsRepository>()));
  sl.registerFactory<SavingsBloc>(
    () => SavingsBloc(
      getSavings: sl<GetSavings>(),
      getWithdrawals: sl<GetWithdrawals>(),
      realtimeService: sl<RealtimeService>(),
    ),
  );

  // ---------- transactions ----------
  sl.registerLazySingleton<TransactionsRemoteDataSource>(
    () => Env.useFakeApi
        ? TransactionsFakeDataSource()
        : TransactionsRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<TransactionsRepository>(
    () => TransactionsRepositoryImpl(
      remote: sl<TransactionsRemoteDataSource>(),
    ),
  );
  sl.registerLazySingleton<GetTransactions>(
    () => GetTransactions(sl<TransactionsRepository>()),
  );
  sl.registerLazySingleton<GetHistory>(
    () => GetHistory(sl<TransactionsRepository>()),
  );
  sl.registerFactory<TransactionsBloc>(
    () => TransactionsBloc(
      getTransactions: sl<GetTransactions>(),
      getHistory: sl<GetHistory>(),
      realtimeService: sl<RealtimeService>(),
    ),
  );

  // ---------- targets ----------
  sl.registerLazySingleton<TargetsRemoteDataSource>(
    () => Env.useFakeApi
        ? TargetsFakeDataSource()
        : TargetsRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<TargetsRepository>(
    () => TargetsRepositoryImpl(remote: sl<TargetsRemoteDataSource>()),
  );
  sl.registerLazySingleton<GetTargets>(
    () => GetTargets(sl<TargetsRepository>()),
  );
  sl.registerLazySingleton<CreateTarget>(
    () => CreateTarget(sl<TargetsRepository>()),
  );
  sl.registerLazySingleton<UpdateTarget>(
    () => UpdateTarget(sl<TargetsRepository>()),
  );
  sl.registerLazySingleton<DeleteTarget>(
    () => DeleteTarget(sl<TargetsRepository>()),
  );
  sl.registerLazySingleton<SaveTargetDraft>(
    () => SaveTargetDraft(sl<TargetsRepository>()),
  );
  sl.registerFactory<TargetsBloc>(
    () => TargetsBloc(
      getTargets: sl<GetTargets>(),
      createTarget: sl<CreateTarget>(),
      updateTarget: sl<UpdateTarget>(),
      deleteTarget: sl<DeleteTarget>(),
      saveTargetDraft: sl<SaveTargetDraft>(),
      realtimeService: sl<RealtimeService>(),
    ),
  );

  // ---------- messages ----------
  sl.registerLazySingleton<MessagesRemoteDataSource>(
    () => Env.useFakeApi
        ? MessagesFakeDataSource()
        : MessagesRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<MessagesRepository>(
    () => MessagesRepositoryImpl(remote: sl<MessagesRemoteDataSource>()),
  );
  sl.registerLazySingleton<GetMessages>(
    () => GetMessages(sl<MessagesRepository>()),
  );
  sl.registerLazySingleton<SendMessage>(
    () => SendMessage(sl<MessagesRepository>()),
  );
  sl.registerLazySingleton<MarkMessagesRead>(
    () => MarkMessagesRead(sl<MessagesRepository>()),
  );
  sl.registerFactory<MessagesBloc>(
    () => MessagesBloc(
      getMessages: sl<GetMessages>(),
      sendMessage: sl<SendMessage>(),
      markMessagesRead: sl<MarkMessagesRead>(),
      realtimeService: sl<RealtimeService>(),
    ),
  );

  // ---------- notifications ----------
  sl.registerLazySingleton<NotificationsRemoteDataSource>(
    () => Env.useFakeApi
        ? NotificationsFakeDataSource()
        : NotificationsRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(
      remote: sl<NotificationsRemoteDataSource>(),
    ),
  );
  sl.registerLazySingleton<GetNotifications>(
    () => GetNotifications(sl<NotificationsRepository>()),
  );
  sl.registerLazySingleton<GetUnreadNotificationCount>(
    () => GetUnreadNotificationCount(sl<NotificationsRepository>()),
  );
  sl.registerLazySingleton<MarkNotificationRead>(
    () => MarkNotificationRead(sl<NotificationsRepository>()),
  );
  sl.registerLazySingleton<MarkAllNotificationsRead>(
    () => MarkAllNotificationsRead(sl<NotificationsRepository>()),
  );
  sl.registerLazySingleton<UnreadCountCubit>(
    () => UnreadCountCubit(
      getUnreadCount: sl<GetUnreadNotificationCount>(),
      realtimeService: sl<RealtimeService>(),
    ),
  );
  sl.registerFactory<NotificationsBloc>(
    () => NotificationsBloc(
      getNotifications: sl<GetNotifications>(),
      markNotificationRead: sl<MarkNotificationRead>(),
      markAllNotificationsRead: sl<MarkAllNotificationsRead>(),
      unreadCountCubit: sl<UnreadCountCubit>(),
      realtimeService: sl<RealtimeService>(),
    ),
  );

  // ---------- settings ----------
  sl.registerLazySingleton<SettingsRemoteDataSource>(
    () => Env.useFakeApi
        ? SettingsFakeDataSource()
        : SettingsRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(remote: sl<SettingsRemoteDataSource>()),
  );
  sl.registerLazySingleton<GetProfile>(
    () => GetProfile(sl<SettingsRepository>()),
  );
  sl.registerLazySingleton<UpdateAvatar>(
    () => UpdateAvatar(sl<SettingsRepository>()),
  );
  sl.registerLazySingleton<UploadProfilePhoto>(
    () => UploadProfilePhoto(sl<SettingsRepository>()),
  );
  sl.registerLazySingleton<UpdateLanguage>(
    () => UpdateLanguage(sl<SettingsRepository>()),
  );
  sl.registerLazySingleton<ChangeAccountPassword>(
    () => ChangeAccountPassword(sl<SettingsRepository>()),
  );
  sl.registerLazySingleton<ProfileAvatarCubit>(
    () => ProfileAvatarCubit(getProfile: sl<GetProfile>()),
  );
  sl.registerFactory<SettingsBloc>(
    () => SettingsBloc(
      getProfile: sl<GetProfile>(),
      updateAvatar: sl<UpdateAvatar>(),
      uploadProfilePhoto: sl<UploadProfilePhoto>(),
      updateLanguage: sl<UpdateLanguage>(),
      changeAccountPassword: sl<ChangeAccountPassword>(),
      profileAvatarCubit: sl<ProfileAvatarCubit>(),
    ),
  );
}