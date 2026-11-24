import 'package:bloc_test/bloc_test.dart';
import 'package:harvest_haven_mobile/core/storage/secure_storage.dart';
import 'package:harvest_haven_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/change_password.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/request_reset_code.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/sign_in.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/sign_up.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/verify_reset_code.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:harvest_haven_mobile/features/home/data/datasources/home_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/home/domain/repositories/home_repository.dart';
import 'package:harvest_haven_mobile/features/home/domain/usecases/get_dashboard.dart';
import 'package:mocktail/mocktail.dart';

// auth
class MockAuthRepository extends Mock implements AuthRepository {}

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockSecureStore extends Mock implements SecureStore {}

class MockSignIn extends Mock implements SignIn {}

class MockSignUp extends Mock implements SignUp {}

class MockRequestResetCode extends Mock implements RequestResetCode {}

class MockVerifyResetCode extends Mock implements VerifyResetCode {}

class MockChangePassword extends Mock implements ChangePassword {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class MockSignUpCubit extends MockCubit<AuthState> implements SignUpCubit {}

// home
class MockHomeRepository extends Mock implements HomeRepository {}

class MockHomeRemoteDataSource extends Mock implements HomeRemoteDataSource {}

class MockGetDashboard extends Mock implements GetDashboard {}