# Phase 7 verification

The Phase 7.13 branch includes the combined changes for F01 through F10, backup and restore, and cross-feature integration. Phase 7.1 through 7.3 are on main. Review the remaining changes in order from PR #4 through the closeout PR. Each branch builds on its predecessor.

## Automated checks

| Check | Result |
|---|---|
| `dart analyze` | No issues found |
| `flutter test` | 203 passed |
| Android debug APK | Built and installed on SpendFlow_API_36 |
| `flutter test integration_test/app_foundation_test.dart -d emulator-5554` | 7 passed |

Use the device ID from `flutter devices` when rerunning on another emulator.

## What the checks cover

- Migration tests upgrade SQLite fixtures from v1, v2, v3 and v6 to schema v7 and check existing records. A restore test also checks that upgrading a v6 backup leaves the source file unchanged.
- The monthly copy test checks that recurring plans carry forward while actual transactions, one-off expenses and date overrides stay in their original month.
- An Android UI test starts with THB 1,000 of forecast income in February 2027. Planning THB 10.50 per day for 28 days leaves THB 706. Recording THB 25 outside the plan leaves THB 681. The report shows THB 294 planned and THB 25 actual, and SQLite records 2,500 satang.
- The cross-screen test uses an in-memory database. Separate Android tests exercise on-disk persistence and backup restoration.

## Remaining manual checks

Exercise the Android document picker for export, import and cancellation with a disposable database. Backup files are unencrypted. Keep them in private storage. Release signing and release build verification remain part of Phase 9.
