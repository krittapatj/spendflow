import 'package:spendflow/core/errors/app_exception.dart';

final class DuplicateMonthlyPlanException extends AppException {
  const DuplicateMonthlyPlanException()
    : super('มีแผนรายเดือนนี้แล้ว', code: 'MONTHLY_PLAN_EXISTS');
}

final class MonthlyPlanNotFoundException extends AppException {
  const MonthlyPlanNotFoundException()
    : super('ไม่พบแผนรายเดือน', code: 'MONTHLY_PLAN_NOT_FOUND');
}
