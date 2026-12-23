import 'package:spendflow/shared/domain/value_objects/money.dart';

enum IncomeKind {
  fixed('รายรับคงที่'),
  daily('รายรับตามประเภทวัน'),
  oneTime('รายรับครั้งเดียว');

  const IncomeKind(this.label);

  final String label;
}

final class IncomeDraft {
  static const maxAmountSatang = 9999999999;

  final String title;
  final IncomeKind kind;
  final Money amount;
  final DateTime? dueDate;
  final Set<int>? eligibleDayTypeIds;
  final bool isFamilySupport;

  const IncomeDraft({
    required this.title,
    required this.kind,
    required this.amount,
    required this.dueDate,
    this.eligibleDayTypeIds,
    this.isFamilySupport = false,
  });
}
