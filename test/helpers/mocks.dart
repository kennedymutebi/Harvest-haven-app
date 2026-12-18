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
import 'package:harvest_haven_mobile/features/home/domain/usecases/get_home_analytics.dart';
import 'package:harvest_haven_mobile/features/messages/data/datasources/messages_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/messages/domain/repositories/messages_repository.dart';
import 'package:harvest_haven_mobile/features/messages/domain/usecases/get_messages.dart';
import 'package:harvest_haven_mobile/features/messages/domain/usecases/mark_messages_read.dart';
import 'package:harvest_haven_mobile/features/messages/domain/usecases/send_message.dart';
import 'package:harvest_haven_mobile/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/get_notifications.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/get_unread_notification_count.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/mark_all_notifications_read.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/mark_notification_read.dart';
import 'package:harvest_haven_mobile/features/savings/data/datasources/savings_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/savings/domain/repositories/savings_repository.dart';
import 'package:harvest_haven_mobile/features/savings/domain/usecases/get_savings.dart';
import 'package:harvest_haven_mobile/features/savings/domain/usecases/get_withdrawals.dart';
import 'package:harvest_haven_mobile/features/settings/data/datasources/settings_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/settings/domain/repositories/settings_repository.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/change_account_password.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/get_profile.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/update_avatar.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/upload_profile_photo.dart';
import 'package:harvest_haven_mobile/features/targets/data/datasources/targets_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/targets/domain/repositories/targets_repository.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/create_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/delete_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/get_targets.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/save_target_draft.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/update_target.dart';
import 'package:harvest_haven_mobile/features/transactions/data/datasources/transactions_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/usecases/get_history.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/usecases/get_transactions.dart';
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

class MockGetHomeAnalytics extends Mock implements GetHomeAnalytics {}

// savings
class MockSavingsRepository extends Mock implements SavingsRepository {}

class MockSavingsRemoteDataSource extends Mock
    implements SavingsRemoteDataSource {}

class MockGetSavings extends Mock implements GetSavings {}

class MockGetWithdrawals extends Mock implements GetWithdrawals {}

// transactions
class MockTransactionsRepository extends Mock
    implements TransactionsRepository {}

class MockTransactionsRemoteDataSource extends Mock
    implements TransactionsRemoteDataSource {}

class MockGetTransactions extends Mock implements GetTransactions {}

class MockGetHistory extends Mock implements GetHistory {}

// targets
class MockTargetsRepository extends Mock implements TargetsRepository {}

class MockTargetsRemoteDataSource extends Mock
    implements TargetsRemoteDataSource {}

class MockGetTargets extends Mock implements GetTargets {}

class MockCreateTarget extends Mock implements CreateTarget {}

class MockUpdateTarget extends Mock implements UpdateTarget {}

class MockDeleteTarget extends Mock implements DeleteTarget {}

class MockSaveTargetDraft extends Mock implements SaveTargetDraft {}

// messages
class MockMessagesRepository extends Mock implements MessagesRepository {}

class MockMessagesRemoteDataSource extends Mock
    implements MessagesRemoteDataSource {}

class MockGetMessages extends Mock implements GetMessages {}

class MockSendMessage extends Mock implements SendMessage {}

class MockMarkMessagesRead extends Mock implements MarkMessagesRead {}

// notifications
class MockNotificationsRepository extends Mock
    implements NotificationsRepository {}

class MockNotificationsRemoteDataSource extends Mock
    implements NotificationsRemoteDataSource {}

class MockGetNotifications extends Mock implements GetNotifications {}

class MockGetUnreadNotificationCount extends Mock
    implements GetUnreadNotificationCount {}

class MockMarkNotificationRead extends Mock implements MarkNotificationRead {}

class MockMarkAllNotificationsRead extends Mock
    implements MarkAllNotificationsRead {}

// settings
class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockSettingsRemoteDataSource extends Mock
    implements SettingsRemoteDataSource {}

class MockGetProfile extends Mock implements GetProfile {}

class MockUpdateAvatar extends Mock implements UpdateAvatar {}

class MockUploadProfilePhoto extends Mock implements UploadProfilePhoto {}

class MockChangeAccountPassword extends Mock implements ChangeAccountPassword {}