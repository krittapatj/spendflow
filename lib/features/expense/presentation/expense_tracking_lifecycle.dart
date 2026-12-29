import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/reports/presentation/report_provider.dart';

class ExpenseTrackingLifecycle extends ConsumerStatefulWidget {
  const ExpenseTrackingLifecycle({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ExpenseTrackingLifecycle> createState() =>
      _ExpenseTrackingLifecycleState();
}

class _ExpenseTrackingLifecycleState
    extends ConsumerState<ExpenseTrackingLifecycle> {
  late final AppLifecycleListener _listener;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onResume: _synchronize);
    WidgetsBinding.instance.addPostFrameCallback((_) => _synchronize());
  }

  void _synchronize() {
    if (!mounted || _running) return;
    unawaited(_run());
  }

  Future<void> _run() async {
    _running = true;
    try {
      await ref.read(expenseTrackingRepositoryProvider).synchronize();
      if (mounted) {
        ref.invalidate(expenseLedgerProvider);
        ref.invalidate(reportProvider);
      }
    } catch (_) {
      // SQLite exceptions can include statement arguments, even in debug logs.
      FlutterError.reportError(
        const FlutterErrorDetails(
          exception: 'Automatic expense synchronization failed.',
          library: 'daily expense tracking',
        ),
      );
    } finally {
      _running = false;
    }
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
