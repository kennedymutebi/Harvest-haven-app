# Harvest Haven (`harvest_haven_mobile`) — Project Handover

**Project:** Harvest Haven — Twezimbe Development Group savings mobile app  
**Stack:** Flutter / Dart (Frontend ONLY)  
**Backend:** Separate Django REST API hosted on VPS (**not** part of this repository)  
**Architecture:** Feature-first Clean Architecture (`domain` / `data` / `presentation`)  
**State Management:** `flutter_bloc` (`Bloc` & `Cubit`) + `equatable` + `dartz` (`Either<Failure, T>`)  
**Navigation:** `go_router` (`StatefulShellRoute.indexedStack` with 4 persistent bottom tabs)  
**Visual Reference:** 21 exported Figma PNG screens (`C:\Users\USER\Desktop\figma_exports`)

---

## 1. Current Status — Completed Phases 0–7

All **8 planned UI implementation phases (Phases 0–7)** covering all **21 Figma screens** are complete and individually verified with `dart analyze` and `flutter test --no-pub`.

| Phase | Scope | Status |
|---|---|---|
| **Phase 0** | Foundation & prerequisite fixes (fixed swapped `home` files, shared `PageHeader`, `AppButton` / `MetricCard` / `AppTheme` updates, `go_router` 4-tab `StatefulShellRoute.indexedStack`, `app.dart`, `main.dart`) | Complete & verified (31/31 tests) |
| **Phase 1** | Onboarding & Authentication UI polish (`PadlockIllustration` CustomPaint, `SignInPage` bottom band, `SignUpPage` wrap fix, `VerifyCodePage` solid green `Resend` + left-aligned link, pre-existing auth test fixes) | Complete & verified (88/88 tests) |
| **Phase 2** | Home Dashboard refinement (`Group 12330.png`) & separate Analytics screen (`Transaction Report#2.png` inside Branch 0) with `BalanceBarChart` and `fl_chart` `MonthlySavingsChart` | Complete & verified (35/35 tests) |
| **Phase 3** | Savings (`Group 12353.png`) & Withdrawals (`Interest Rate.png`) with shared `SavingsSummaryBanner`, `SavingsRow`, `SavingsBloc`, and Home branch routes | Complete & verified (25/25 tests) |
| **Phase 4** | Transaction Report (`Transaction Report (2).png`) & Payment History (`Payemt Jhistory.png`) with `Daily`/`Monthly`/`Annual` tabs, expandable `MonthSummaryCard`s, and `TransactionsBloc` | Complete & verified (25/25 tests) |
| **Phase 5** | Savings Targets (`Transaction Report (1).png`, `Transaction Report.png`, `Transfer Money#3.png`) with `ConsolidatedProgressCard`, `TargetCard`, `NewTargetPage`, quick-add `UGX` chips, drafts sheet, `ConfettiCheckBadge`, and `TargetsBloc` | Complete & verified (33/33 tests) |
| **Phase 6** | Messages / Talk to us (`Message.png`, `Message (1).png`) & Notifications (`Message (2).png`) with `ChatBubble`, `MessageInput`, `NotificationTile`, category-based routing, `MessagesBloc`, and `NotificationsBloc` | Complete & verified (33/33 tests) |
| **Phase 7** | Settings & Profile (`Setting #1.png`) & In-App Change Password (`Group 12350.png`) with `ProfileAvatarPicker`, `SettingsTile`, language/info sheets, disabled-until-valid password form, and `SettingsBloc` | Complete & verified (34/34 tests) |

**Next Stage (not yet started):** Full-project verification (`dart analyze` + full `flutter test --no-pub`), adding `Poppins` `.ttf` fonts, resolving minor remaining housekeeping stubs, connecting confirmed Django REST API endpoints, and running/testing on Android.

---

## 2. Implemented Screens & Figma Mapping (All 21 Exports)

| # | Screen | Figma Export | Route | Flutter Page |
|---|---|---|---|---|
| 1 | Onboarding | `Landing page.png` | `/onboarding` | `lib/features/onboarding/presentation/pages/onboarding_page.dart` |
| 2 | Sign In | `Sign in.png` | `/sign-in` | `lib/features/auth/presentation/pages/sign_in_page.dart` |
| 3 | Sign Up | `Sign Up #1.png` | `/sign-up` | `lib/features/auth/presentation/pages/sign_up_page.dart` |
| 4 | Forgot Password | `Forget Password #1.png` | `/forgot-password` | `lib/features/auth/presentation/pages/forgot_password_page.dart` |
| 5 | Verify Reset Code | `Forget Password #2.png` | `/forgot-password/verify` | `lib/features/auth/presentation/pages/verify_code_page.dart` |
| 6 | Change Password (Reset) | `Change Password #1.png` | `/forgot-password/change` | `lib/features/auth/presentation/pages/change_password_page.dart` |
| 7 | Password Changed | `Change Password #2.png` | `/forgot-password/done` | `lib/features/auth/presentation/pages/password_changed_page.dart` |
| 8 | Home Dashboard | `Group 12330.png` | `/home` (Branch 0) | `lib/features/home/presentation/pages/home_page.dart` |
| 9 | Home Analytics / Charts | `Transaction Report#2.png` | `/home/analytics` (Branch 0) | `lib/features/home/presentation/pages/analytics_page.dart` |
| 10 | Savings | `Group 12353.png` | `/home/savings` (Branch 0) | `lib/features/savings/presentation/pages/savings_page.dart` |
| 11 | Withdrawals | `Interest Rate.png` | `/home/withdrawals` (Branch 0) | `lib/features/savings/presentation/pages/withdrawals_page.dart` |
| 12 | Transaction Report | `Transaction Report (2).png` | `/home/transactions` (Branch 0) | `lib/features/transactions/presentation/pages/transaction_report_page.dart` |
| 13 | Payment History | `Payemt Jhistory.png` | `/home/history` (Branch 0) | `lib/features/transactions/presentation/pages/history_page.dart` |
| 14 | Savings Targets Overview | `Transaction Report (1).png` | `/targets` (Branch 1) | `lib/features/targets/presentation/pages/targets_page.dart` |
| 15 | New Savings Target | `Transaction Report.png` | `/targets/new` (Branch 1) | `lib/features/targets/presentation/pages/new_target_page.dart` |
| 16 | Target Created Confirmation | `Transfer Money#3.png` | `/targets/created` (Branch 1) | `lib/features/targets/presentation/pages/target_created_page.dart` |
| 17–18 | Talk to us (Idle & Keyboard Open) | `Message.png`, `Message (1).png` | `/messages` (Branch 2) | `lib/features/messages/presentation/pages/chat_page.dart` |
| 19 | Notifications | `Message (2).png` | `/home/notifications` (Branch 0) | `lib/features/notifications/presentation/pages/notifications_page.dart` |
| 20 | Settings & Profile | `Setting #1.png` | `/settings` (Branch 3) | `lib/features/settings/presentation/pages/settings_page.dart` |
| 21 | In-App Change Password | `Group 12350.png` | `/settings/change-password` (Branch 3) | `lib/features/settings/presentation/pages/change_account_password_page.dart` |

Design decisions enforced across all screens:
- **Currency:** `UGX` used consistently throughout via `Money.ugx(...)` (`lib/core/utils/currency_formatter.dart`) and `AmountText`.
- **Copy cleanup:** Minor Figma typos corrected (`Performance`, `Daily`, `Monthly`, `Withdrawals`, `Customer ID`, `<Target Name> target has been set`, `Notifications`).
- **Padlock illustration:** Rendered via `PadlockIllustration` (`CustomPaint` in `lib/features/auth/presentation/widgets/padlock_illustration.dart`) as fallback for missing `assets/images/sign_in_lock.png`.
- **Responsive testing:** Key screens verified on both `430×932` and compact `360×640` Android viewports (including simulated open keyboard on `ChatPage`).

---

## 3. Architecture & Important Files

### Folder Layout
```text
lib/
├── main.dart                     # WidgetsFlutterBinding, configureDependencies(), runApp(TwezimbeApp)
├── app.dart                      # TwezimbeApp (MaterialApp.router + AppTheme.light)
├── bootstrap.dart                # Unused // TODO stub (preserved, not deleted)
├── shell/main_shell.dart         # MainShell (legacy) + RouterShell (StatefulNavigationShell + AppBottomNavBar)
├── l10n/                         # app_en.arb, app_lg.arb (// TODO stubs for future localization)
├── core/
│   ├── config/env.dart           # BASE_URL & USE_FAKE_API compile-time flags
│   ├── di/injection.dart         # GetIt service locator (`sl`) registering core + all 8 data-backed features
│   ├── error/                    # exceptions.dart, failures.dart, guard.dart
│   ├── network/                  # dio_client.dart (AuthInterceptor), api_call.dart
│   ├── router/app_router.dart    # AppRoutes & createAppRouter()
│   ├── storage/secure_storage.dart # FlutterSecureStorage wrapper (`auth_token`)
│   ├── theme/                    # colors.dart, text_styles.dart, app_dimens.dart, app_theme.dart
│   ├── utils/                    # currency_formatter.dart, date_utils.dart, validators.dart, view_status.dart
│   └── widgets/                  # Shared UI kit (AppScaffold, PageHeader, AppButton, AppCard, AppTextField,
│                                 # AppTabBar, AmountText, AvatarBellHeader, AppBottomNavBar, MetricCard,
│                                 # OrganicBlob, ProgressRing, StatusChip, LoadingView, ErrorView, EmptyView)
└── features/
    ├── onboarding/               # presentation only
    ├── auth/                     # domain, data (fake + remote), presentation
    ├── home/                     # domain, data (fake + remote), presentation (Dashboard + Analytics)
    ├── savings/                  # domain, data (fake + remote), presentation (Savings + Withdrawals)
    ├── transactions/             # domain, data (fake + remote), presentation (Report + History)
    ├── targets/                  # domain, data (fake + remote), presentation (List + New + Created)
    ├── messages/                 # domain, data (fake + remote), presentation (Talk to us chat)
    ├── notifications/            # domain, data (fake + remote), presentation (Notifications)
    └── settings/                 # domain, data (fake + remote), presentation (Profile + Change Password)
```

### Dependencies (`pubspec.yaml`)
No new packages were added during Phases 0–7. Active runtime packages:
- `flutter_bloc: ^9.1.1`, `equatable: ^3.0.0`, `dartz: ^0.10.1`
- `go_router: ^18.1.4`, `get_it: ^9.3.0`
- `dio: ^5.11.1`, `flutter_secure_storage: ^11.2.0`
- `fl_chart: ^1.3.1`, `intl: ^0.20.3`, `cupertino_icons: ^1.0.8`, `json_annotation: ^4.12.0`
- Dev/test: `flutter_test`, `integration_test`, `flutter_lints`, `mocktail`, `bloc_test`, `build_runner`, `json_serializable`

---

## 4. Routing & State Management

### Routing (`lib/core/router/app_router.dart`)
- **Unauthenticated routes (outside bottom-nav shell):**
  - `/onboarding` → `/sign-in` → `/sign-up`, `/terms`
  - `/forgot-password` (`ShellRoute` sharing one `ForgotPasswordCubit` across `/forgot-password`, `/verify`, `/change`, `/done`; exits to `/sign-in` via `context.go(AppRoutes.signIn)`).
- **Authenticated 4-Tab Shell (`StatefulShellRoute.indexedStack` → `RouterShell`):**
  - **Branch 0 (`Home`)**: `/home`, `/home/analytics`, `/home/savings`, `/home/withdrawals`, `/home/transactions`, `/home/history`, `/home/notifications`.
    - Home shortcuts: `View report` → `/home/transactions` (which links to `/home/history`), `Last month >` / `This month >` → `/home/analytics`, `View savings` → `/home/savings`, `View withdrawals` → `/home/withdrawals`, Bell → `/home/notifications`, Avatar → `/settings`.
    - Notification taps route by category: `saving` → `/home/savings`, `withdraw` → `/home/withdrawals`, `finance` → `/home/transactions`, `account` → `/settings`, `alert` → detail bottom sheet.
  - **Branch 1 (`Target`)**: `ShellRoute` sharing one `TargetsBloc` across `/targets`, `/targets/new`, `/targets/created`.
  - **Branch 2 (`Message`)**: `/messages` (`ChatPage`).
  - **Branch 3 (`Setting`)**: `ShellRoute` sharing one `SettingsBloc` across `/settings`, `/settings/change-password`.
- Sub-screens pushed inside any branch keep the 4-tab `AppBottomNavBar` visible and preserve tab state.

### State Management Summary
| Feature | BLoC / Cubit | Notes |
|---|---|---|
| Auth | `AuthBloc`, `SignUpCubit`, `ForgotPasswordCubit` | Uses `AuthStatus`; `ForgotPasswordCubit` tracks `ResetStep` |
| Home | `HomeCubit`, `AnalyticsCubit` | Uses `ViewStatus`; preserves cached data on refresh failure |
| Savings | `SavingsBloc` | Events: `SavingsRequested`, `WithdrawalsRequested` |
| Transactions | `TransactionsBloc` | Events: `TransactionsRequested`, `HistoryRequested(period)` |
| Targets | `TargetsBloc` | Loads overview, filters/sorts, creates targets, saves drafts |
| Messages | `MessagesBloc` | Events: `MessagesRequested`, `MessageSent(text)` |
| Notifications | `NotificationsBloc` | Events: `NotificationsRequested`, `NotificationReadMarked(id)` |
| Settings | `SettingsBloc` | Profile load, avatar preset update, language change, in-app password change |

---

## 5. Backend Integration Status & Fake Data Usage

### Environment Configuration (`lib/core/config/env.dart`)
- `BASE_URL` (default: `https://api.example.com/api`)
- `USE_FAKE_API` (default: `true` — injects `*FakeDataSource` implementations in `lib/core/di/injection.dart`)

To switch to the live Django REST API:
```powershell
flutter run --dart-define=USE_FAKE_API=false --dart-define=BASE_URL=https://your-vps-domain/api
```
> Note: `AuthInterceptor` (`lib/core/network/dio_client.dart`) attaches `Authorization: Bearer <token>` from `SecureStore` (`auth_token`). Verify whether your Django REST API uses `Bearer` (SimpleJWT) or `Token` (DRF TokenAuth) and update `dio_client.dart` accordingly.

### Development Fake Data Credentials (`USE_FAKE_API=true`)
- **Sign in:** `kennedy` / `123456`
- **Sign up:** any username + user ID `IM077` or `AMT0989`
- **Forgot password:** user ID `IM077` or `AMT0989`, any valid email, verification code `8422`
- All other features (`home`, `savings`, `transactions`, `targets`, `messages`, `notifications`, `settings`) serve clearly labeled development sample data matching the Figma designs.

### Existing (Assumed) Remote Endpoints Preserved Untouched
| Feature | Method & Path | File |
|---|---|---|
| Auth | `POST /auth/login`, `POST /auth/register`, `POST /auth/forgot-password`, `POST /auth/verify-code`, `POST /auth/reset-password` | `lib/features/auth/data/datasources/auth_remote_datasource.dart` |
| Home Dashboard | `GET /dashboard` | `lib/features/home/data/datasources/home_remote_datasource.dart` |

### Outstanding Backend Endpoints (Explicit `UnimplementedError` Placeholders)
No URLs were invented. Each remote datasource throws `UnimplementedError` (mapped gracefully to `ServerFailure` in repositories) until your Django REST API endpoints are confirmed:

| Feature | Remote Datasource Placeholder | Required JSON Response / Request Contract |
|---|---|---|
| **Home Analytics** | `HomeRemoteDataSourceImpl.getAnalytics` | `{ total_saving_this_month, balance, selected_month, unread_notifications, balance_series: [{month, low, mid, high}], monthly_savings: [{month, amount}] }` |
| **Savings** | `SavingsRemoteDataSourceImpl.getSavings` | `{ total_amount, unread_notifications, entries: [{id, date, amount}] }` |
| **Withdrawals** | `SavingsRemoteDataSourceImpl.getWithdrawals` | `{ total_amount, unread_notifications, entries: [{id, date, amount}] }` |
| **Transaction Report** | `TransactionsRemoteDataSourceImpl.getTransactions` | `{ unread_notifications, entries: [{id, type ("deposit"|"withdrawal"), title, subtitle?, amount, date_group}] }` |
| **Payment History** | `TransactionsRemoteDataSourceImpl.getHistory(period)` | Query `daily` / `monthly` / `annual` → `[{id, period_label, as_of_date?, total_collected, total_withdrawn, charges, closing_balance}]` |
| **Savings Targets** | `TargetsRemoteDataSourceImpl.getTargets`, `createTarget`, `saveDraft` | Overview: `{ unread_notifications, targets: [...], drafts: [...] }`; Item: `{id, name, saved_amount, target_amount, category, target_date?, is_priority, is_draft, status_caption?}` |
| **Messages** | `MessagesRemoteDataSourceImpl.getMessages`, `sendMessage` | Thread: `{ unread_notifications, messages: [{id, text, is_from_me, date_label}] }`; Send body: `{ text }` |
| **Notifications** | `NotificationsRemoteDataSourceImpl.getNotifications` | List of `{id, category ("saving"|"finance"|"alert"|"account"|"withdraw"), title, body, date_label, is_read}` |
| **Settings & Profile** | `SettingsRemoteDataSourceImpl.getProfile`, `updateAvatar`, `changePassword` | Profile: `{customer_id, full_name, avatar_url?, language?}`; Password change body: `{current_password, new_password}` |

Additional backend/auth considerations for production:
- Startup token check / session restoration (app currently always starts at `/onboarding`).
- Logout action calling `SecureStore.clear()` and redirecting to `/sign-in`.
- Parsing Django validation error response bodies inside `apiCall` (`lib/core/network/api_call.dart`) instead of generic `ServerException`.

---

## 6. Missing Assets & Fonts

### Missing Poppins Font Files
`AppTheme` and `AppText` already specify `fontFamily: 'Poppins'`, but the static font files are not yet present:
1. Download static TTF weights from Google Fonts (`Poppins`):
   - `assets/fonts/Poppins-Regular.ttf` (400)
   - `assets/fonts/Poppins-Medium.ttf` (500)
   - `assets/fonts/Poppins-SemiBold.ttf` (600)
   - `assets/fonts/Poppins-Bold.ttf` (700)
2. Uncomment lines 44–53 in `pubspec.yaml`.

### Optional Image / Localization Items
- `assets/images/sign_in_lock.png` (optional; `PadlockIllustration` CustomPaint currently renders in its place).
- `lib/l10n/app_en.arb` and `lib/l10n/app_lg.arb` (still `// TODO` stubs; ready when localization is enabled).

---

## 7. Windows Commands (Analyze, Test, and Run)

> **Environment notes verified on this machine:**
> - Flutter SDK path: `C:\src\flutter\bin` (not in default PowerShell `PATH`; prepend it per session).
> - Windows Developer Mode symlinks are currently disabled, so `flutter pub get` (or `flutter analyze` without `--no-pub`) fails when generating Windows plugin symlinks. Either enable Developer Mode (`start ms-settings:developers`) **or** use `dart analyze` and `flutter test --no-pub`.
> - Flutter SDK on this machine is pre-release `v3.47.0-0.0.pre`, which emits benign `info` notices about `package:flutter/material.dart` deprecation. Zero `error` or `warning` diagnostics exist across `lib/` and implemented tests.

### Set Flutter PATH (PowerShell)
```powershell
$env:Path = "C:\src\flutter\bin;" + $env:Path
```

### Static Analysis
```powershell
dart analyze lib/
dart analyze test/
```

### Run Unit, BLoC, Widget & Router Tests
```powershell
# All implemented test suites (excluding empty stub test/features/home/presentation/bloc/home_bloc_test.dart)
flutter test --no-pub test/core/ test/shell/ test/features/onboarding/ test/features/auth/ test/features/home/data/ test/features/home/domain/ test/features/home/presentation/bloc/home_cubit_test.dart test/features/home/presentation/bloc/analytics_cubit_test.dart test/features/home/presentation/pages/ test/features/savings/ test/features/transactions/ test/features/targets/ test/features/messages/ test/features/notifications/ test/features/settings/
```

### Run on Android Emulator / Device
```powershell
# Check connected Android devices/emulators
flutter devices

# Run with development sample data (default USE_FAKE_API=true)
flutter run -d <device_id>

# Run against live Django REST API
flutter run -d <device_id> --dart-define=USE_FAKE_API=false --dart-define=BASE_URL=https://your-vps-domain/api
```

---

## 8. Remaining Final Testing & Housekeeping Steps

Before release / Android UAT, complete these remaining items:
1. **Add Poppins `.ttf` font files** to `assets/fonts/` and uncomment the `fonts:` section in `pubspec.yaml`.
2. **Resolve minor pre-existing test housekeeping files** (preserved untouched per no-delete rule):
   - `test/features/home/presentation/bloc/home_bloc_test.dart` (0-byte empty file causing `Undefined name 'main'` if running bare `flutter test --no-pub`).
   - `test/core/error/guard_test.dar` (missing `.t` in `.dart` extension, so `flutter test` currently skips it).
   - `test/core/utils/currency_formatter_test.dart` (empty `void main() {}` stub).
   - `integration_test/sign_in_to_create_target_test.dart` (empty `void main() {}` stub — ready for full E2E Android integration test).
   - Unused `// TODO` stubs: `lib/bootstrap.dart`, `lib/features/auth/presentation/widgets/auth_header.dart`.
3. **Run full-project verification:** `dart analyze lib/ test/` and full `flutter test --no-pub`.
4. **Manual Android device/emulator verification:**
   - Enable Windows Developer Mode (`start ms-settings:developers`) if building plugins on Windows.
   - Verify all 21 screens visually against `C:\Users\USER\Desktop\figma_exports` on both small (`360dp`) and standard (`412–430dp`) Android screens, including soft-keyboard behavior on Auth forms, New Target, Chat, and In-App Change Password.
5. **Wire real Django REST API endpoints** into the `*RemoteDataSourceImpl` classes and verify with `--dart-define=USE_FAKE_API=false`.
