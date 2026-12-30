[SpendFlow](../README.md) · [คู่มือใช้งาน](user-guide.md) · [Changelog](../CHANGELOG.md)

# Development

SpendFlow is a Thai-language Android expense planner. The app runs offline, without a backend, account or bank integration. It stores amounts as integer satang and keeps financial data in SQLite on the device.

## Local setup

The 1.0.0 build used Flutter 3.50.1, Dart 3.14.0 and Android SDK 36. Use a separate test device or emulator with disposable data. Debug and release builds share the package ID `dev.krittapat.spendflow` and use different signing keys.

```sh
git clone https://github.com/krittapatj/spendflow.git
cd spendflow
flutter doctor
flutter pub get
flutter devices
flutter run -d DEVICE_ID
```

Replace `DEVICE_ID` with the emulator ID from `flutter devices`. Generated Drift files are tracked. Regenerate them after changing any Drift definitions.

```sh
dart run build_runner build
```

## Tests

```sh
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
flutter test test/core/database/
flutter test integration_test -d DEVICE_ID --no-uninstall -r expanded
```

For the optional Android document picker test, use the command below. Cancel the first import, save the generated `SF8-…` file in Downloads, then choose that exact file when the picker reopens.

```sh
flutter test --dart-define=TEST_DOCUMENT_PICKER=true integration_test/app_foundation_test.dart -d DEVICE_ID --no-uninstall -r expanded
```

## Android release

Release builds load local JKS signing settings from `android/key.properties`. Keep that file, passwords, signing keys, financial data and backup files out of Git. The release build requires the correct local signing configuration. Preserve the signing key and increment the build number for updates.

```sh
flutter build apk --release
```

Use the full build command after integration tests so Flutter regenerates the release plugin list. Check the package ID, version and signing certificate of `build/app/outputs/flutter-apk/app-release.apk` before distribution.

## Technology Stack

| Category | Technology |
|---|---|
| Framework | Flutter |
| Language | Dart |
| UI | Material Design 3 / material_ui |
| State Management | Riverpod |
| Navigation | GoRouter |
| Database | SQLite |
| Database ORM | Drift |
| Localization | Flutter Localizations |
| Typography | Noto Sans Thai |
| Testing | Flutter Test / Integration Test |
| Version Control | Git / GitHub |

## Architecture

Code is organised by feature. The presentation layer contains screens, widgets and Riverpod providers. The domain layer owns value objects, entities, calculations and repository interfaces. The data layer implements repositories, SQLite persistence, Drift tables, DAOs and migrations.

## Project Structure

```text
spendflow/
├── android/
├── assets/
│   ├── fonts/
│   ├── icons/
│   └── images/
├── docs/
├── integration_test/
├── lib/
│   ├── app/
│   │   ├── router/
│   │   ├── shell/
│   │   └── theme/
│   ├── core/
│   │   ├── clock/
│   │   ├── constants/
│   │   ├── database/
│   │   │   ├── daos/
│   │   │   ├── migrations/
│   │   │   └── tables/
│   │   ├── errors/
│   │   └── utils/
│   ├── features/
│   │   ├── monthly_plan/
│   │   ├── income/
│   │   ├── calendar/
│   │   ├── expense/
│   │   ├── budget/
│   │   ├── family/
│   │   ├── dashboard/
│   │   ├── reports/
│   │   └── settings/
│   ├── shared/
│   │   ├── domain/
│   │   └── widgets/
│   └── main.dart
├── test/
├── pubspec.yaml
├── pubspec.lock
├── CHANGELOG.md
└── README.md
```

## Database

SpendFlow uses SQLite with Drift for local persistence.

### Current Schema

Schema version 7

| Table | Description |
|---|---|
| app_settings | Application preferences |
| monthly_plans | Monthly plans, family settings, and notes |
| day_types | Day type definitions |
| calendar_days | Day type overrides for specific dates |
| calendar_weekdays | Weekly day types for monthly plans |
| income_plans | Fixed, daily-rate, and one-time income plans |
| income_plan_day_types | Day types eligible for a daily income rate |
| income_receipts | Amounts and dates of actual payments received |
| expense_categories | Expense categories |
| expense_plans | Expense plans assigned to a monthly plan |
| expense_plan_versions | Effective dates and schedules for expense plans |
| expense_plan_rules | Amounts and payers by day type |
| expense_records | Daily spending, including automatic and unplanned entries |
| family_mode_changes | Settlement modes and their effective dates |
| family_payments | Repayments tied to a monthly plan |

The v1 to v2 migration preserves existing data and adds the family settings and
notes columns to existing monthly plans.

## Features

- [x] F01 - Monthly Plan Management
- [x] F02 - Monthly Income Management
- [x] F03 - Calendar Management
- [x] F04 - Expense Planning
- [x] F05 - Daily Expense Tracking
- [x] F06 - Budget and Free Spending
- [x] F07 - Family Settlement
- [x] F08 - Dashboard
- [x] F09 - Reports and Analytics
- [x] F10 - Settings and Data Management

## Design and verification

The documents below record specific milestones. For current installation and backup instructions, use the [installation guide](installation.md) and [backup guide](backup-restore.md).

| Phase | Reference |
|---|---|
| 1 | [Requirements](phase-01/SpendFlow_Requirement_V3.pdf) |
| 2 | [User stories and business rules](phase-02/SpendFlow_Phase2_Design.pdf) |
| 3 | [Technology stack](phase-03/SpendFlow_Phase3_Technology_Stack.pdf) |
| 4–5 | [System and UI design](phase-04-05/SpendFlow_Phase4_5_Design.pdf) |
| 6 | [Foundation verification](phase-06/foundation_verification.md) |
| 7 | [Application verification](phase-07/verification.md) |
| 8 | [Test results](phase-08/final_verification.md) · [Original UAT scenarios](phase-08/uat_checklist.md) |
| 9 | [Readiness review](phase-09/release_readiness.md) · [Data protection](phase-09/data_protection.md) |

## Git workflow

Use `main` as the stable baseline. Existing branch prefixes include `feature/`, `fix/`, `docs/` and `codex/`.

## Commit Convention

```text
feat | Add a new feature
fix | Fix an existing issue
chore | Update project configuration
test | Add or update tests
docs | Update documentation
refactor | Improve code structure
```
