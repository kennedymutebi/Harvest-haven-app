import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/di/injection.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/empty_view.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/forgot_password_flow.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/sign_in_page.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/sign_up_page.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/home_cubit.dart';
import 'package:harvest_haven_mobile/features/home/presentation/pages/home_page.dart';
import 'package:harvest_haven_mobile/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:harvest_haven_mobile/shell/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const TwezimbeApp());
}

class TwezimbeApp extends StatelessWidget {
  const TwezimbeApp({super.key});

  static void _placeholder(BuildContext context, String name) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('$name comes next')),
      ),
    ));
  }

  static void _openShell(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => sl<HomeCubit>()..load(),
          child: Builder(
            builder: (ctx) => MainShell(
              pages: [
                HomePage(
                  onViewReport: () => _placeholder(ctx, 'Report'),
                  onViewSavings: () => _placeholder(ctx, 'Savings'),
                  onViewWithdrawals: () => _placeholder(ctx, 'Withdrawals'),
                  onBellTap: () => _placeholder(ctx, 'Notifications'),
                  onAvatarTap: () => _placeholder(ctx, 'Profile'),
                ),
                const EmptyView(
                    icon: Icons.add_task_rounded,
                    message: 'Savings targets come next'),
                const EmptyView(
                    icon: Icons.mail_outline_rounded,
                    message: 'Messages come next'),
                const EmptyView(
                    icon: Icons.settings_outlined,
                    message: 'Settings come next'),
              ],
            ),
          ),
        ),
      ),
      (route) => false,
    );
  }

  static void _openSignIn(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      settings: const RouteSettings(name: ForgotPasswordFlow.signInRouteName),
      builder: (_) => BlocProvider(
        create: (_) => sl<AuthBloc>(),
        child: Builder(
          builder: (ctx) => SignInPage(
            onSuccess: () => _openShell(ctx),
            onSignUp: () => _openSignUp(ctx),
            onForgotPassword: () => ForgotPasswordFlow.start(ctx),
          ),
        ),
      ),
    ));
  }

  static void _openSignUp(BuildContext signInContext) {
    final messenger = ScaffoldMessenger.of(signInContext);
    Navigator.of(signInContext).push(MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => sl<SignUpCubit>(),
        child: Builder(
          builder: (ctx) => SignUpPage(
            onSignIn: () => Navigator.of(ctx).pop(),
            onTermsTap: () => _placeholder(ctx, 'Terms and Conditions'),
            onSuccess: () {
              Navigator.of(ctx).pop();
              messenger.showSnackBar(const SnackBar(
                  content: Text('Account created. Please sign in.')));
            },
          ),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Twezimbe',
      theme: AppTheme.light,
      home: Builder(
        builder: (context) =>
            OnboardingPage(onNext: () => _openSignIn(context)),
      ),
    );
  }
}