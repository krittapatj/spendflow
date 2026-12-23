import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/income/presentation/income_providers.dart';
import 'package:spendflow/features/reports/data/report_repository.dart';

final reportProvider = FutureProvider.autoDispose
    .family<ReportData?, ReportRange>(
      (ref, range) => ReportRepository(
        ref.watch(databaseProvider),
        ref.watch(expenseTrackingRepositoryProvider),
        ref.watch(incomeRepositoryProvider),
      ).load(range),
    );
