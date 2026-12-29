
# SpendFlow

> Manage your spending, your way.

SpendFlow is an offline personal expense planner
designed to help users manage monthly income,
daily expenses, budgets, and family settlements.

## Project Information

| Item | Description |
|---|---|
| Project Name | SpendFlow |
| Application Type | Personal Expense Planner |
| Platform | Android |
| Target Version | 1.0.0 |
| Current Stage | Phase 9 release preparation, device acceptance pending |
| Language | Thai |
| Connectivity | Offline-first |

## Development Status

The application foundation has been completed
and verified.

Phase 7 has been merged into main.
See the [Phase 8 verification report](docs/phase-08/final_verification.md) and [UAT checklist](docs/phase-08/uat_checklist.md).

### Application Foundation

- [x] Flutter project initialization
- [x] Feature-first project structure
- [x] Material Design 3
- [x] Thai localization
- [x] Noto Sans Thai typography
- [x] Riverpod state management
- [x] Dependency injection
- [x] GoRouter navigation
- [x] Bottom navigation
- [x] Feature placeholder screens
- [x] SQLite and Drift foundation
- [x] Database schema version 1
- [x] Database migration foundation
- [x] Foreign key configuration
- [x] Shared value objects
- [x] Shared UI components
- [x] Foundation testing and verification

## Implemented Features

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

## Core Principles

- Offline-first application.
- No account registration or login.
- No external backend server.
- No cloud database.
- No bank account integration.
- Independent monthly financial plans.
- Monetary values stored as integer satang.
- Local data stored on the user's device.
- Business calculations implemented in pure Dart.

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

## Development Environment

- Flutter 3.50.1
- Dart 3.14.0
- Android SDK
- Android Studio
- Visual Studio Code

## Architecture

SpendFlow follows a feature-first and layered
architecture inspired by MVVM and Clean Architecture.

### Presentation Layer

Responsible for:

- Screens and widgets
- UI state
- Controllers
- Riverpod providers
- User interactions

### Domain Layer

Responsible for:

- Business entities
- Value objects
- Business rules
- Calculations
- Repository interfaces
- Use cases

### Data Layer

Responsible for:

- Repository implementations
- SQLite persistence
- Drift tables and DAOs
- Database migrations
- Data mapping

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
└── README.md
```

## Application Navigation

The application contains five main navigation tabs:

1. Dashboard
2. Calendar
3. Expenses
4. Reports
5. Settings

Open Monthly Plan Management from Dashboard or Settings to create, copy settings
from the previous month, edit, or delete plans.

## Database

SpendFlow uses SQLite with Drift for local persistence.

### Current Schema

Schema Version: 7

Foundation tables:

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

## Getting Started

### 1. Clone Repository

```bash
git clone https://github.com/krittapatj/spendflow.git
cd spendflow
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Generate Drift Code

```bash
dart run build_runner build
```

### 4. Verify Development Environment

```bash
flutter doctor
flutter devices
```

### 5. Run Application

```bash
flutter run
```

To run on a specific Android device:

```bash
flutter run -d DEVICE_ID
```

## Testing

### Format Source Code

```bash
dart format lib test integration_test
```

### Static Analysis

```bash
flutter analyze
```

### Unit, Database and Widget Tests

```bash
flutter test
```

### Database Tests

```bash
flutter test test/core/database/
```

### Android Integration Tests

```bash
flutter test integration_test -d DEVICE_ID --no-uninstall -r expanded
```

### Verification Report

See:

[Application Foundation Verification](docs/phase-06/foundation_verification.md)

## Data Privacy

SpendFlow is designed to operate without an
external server or an internet connection.

Application data is stored locally using SQLite.

Database files, personal backups, environment
secrets, and Android signing keys must not be
committed to the repository.

The live SQLite file stays in Android's private app storage with no
separate database password. Android backup and device transfer are excluded.
Create a manual backup before clearing data, uninstalling or changing devices.

New backup exports default to password protection. Keep your password
separate from the file. SpendFlow cannot recover a forgotten password.
Legacy plaintext backups still work. Anyone with a plaintext copy can read
the full financial history. Only restore files from a trusted source.
See [Phase 9.6 data protection](docs/phase-09/data_protection.md).

## Development Roadmap

| Phase | Description | Status |
|---|---|---|
| 1 | Requirement Analysis | Completed |
| 2 | User Stories and Business Rules | Completed |
| 3 | Technology Stack | Completed |
| 4 | System Design | Completed |
| 5 | UI/UX Design | Completed |
| 6 | Development Environment and Foundation | Completed |
| 7 | Flutter Application Development | Completed |
| 8 | Testing and Debugging | Automated checks passed, UAT pending |
| 9 | Build APK and Release | In progress |

## Git Workflow

- main: Stable development baseline.
- feature/*: Feature development branches.
- fix/*: Bug fixes.
- docs/*: Documentation updates.

## Commit Convention

```text
feat | Add a new feature
fix | Fix an existing issue
chore | Update project configuration
test | Add or update tests
docs | Update documentation
refactor | Improve code structure
```

## License

This project is currently a private personal
development project.

Third-party dependencies and bundled fonts
remain subject to their respective licenses.

---

SpendFlow — Manage your spending, your way.
