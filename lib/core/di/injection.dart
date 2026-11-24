import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:harvest_haven_mobile/core/config/env.dart';
import 'package:harvest_haven_mobile/core/network/dio_client.dart';
import 'package:harvest_haven_mobile/core/storage/secure_storage.dart';
import 'package:harvest_haven_mobile/features/auth/data/datasources/auth_fake_datasource.dart';
import 'package:harvest_haven_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:harvest_haven_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/change_password.dart';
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
import 'package:harvest_haven_mobile/features/home/presentation/bloc/home_cubit.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // core
  sl.registerLazySingleton<SecureStore>(() => SecureStore());
  sl.registerLazySingleton<Dio>(() => buildDio(sl<SecureStore>()));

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
        ? HomeFakeDataSource()
        : HomeRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(remote: sl<HomeRemoteDataSource>()),
  );
  sl.registerLazySingleton<GetDashboard>(
      () => GetDashboard(sl<HomeRepository>()));
  sl.registerFactory<HomeCubit>(
      () => HomeCubit(getDashboard: sl<GetDashboard>()));
}