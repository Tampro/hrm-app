import 'package:attendance/features/leave/data/leave_models.dart';
import 'package:attendance/features/leave/presentation/leave_apply_page.dart';
import 'package:attendance/features/payroll/data/payslip_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dates: only real YYYY-MM-DD days', () {
    expect(parseDate('2026-12-21'), DateTime(2026, 12, 21));
    expect(parseDate(' 2026-12-21 '), DateTime(2026, 12, 21));
    expect(parseDate('2026-02-31'), isNull, reason: 'no rollover to March');
    expect(parseDate('21/12/2026'), isNull);
    expect(parseDate(''), isNull);
    expect(formatDate(DateTime(2027, 1, 5)), '2027-01-05');
  });

  test('my leave types: remaining days may be missing', () {
    final t = MyLeaveType.fromJson({
      'id': '2',
      'name': 'Phép ốm',
      'color': '#F59E0B',
      'requiresApproval': true,
      'remainingDays': 30,
    });
    expect(t.type.name, 'Phép ốm');
    expect(t.remainingDays, 30);
    expect(MyLeaveType.fromJson({'id': '3', 'name': 'x', 'requiresApproval': false}).remainingDays, isNull);
  });

  test('leave application: pending can be cancelled', () {
    final a = LeaveApplication.fromJson({
      'id': '9',
      'leaveType': {'id': '1', 'name': 'DEMO Phép năm', 'color': '#2563EB'},
      'startDate': '2026-12-21',
      'endDate': '2026-12-23',
      'days': 3,
      'reason': 'Family trip',
      'status': 'PENDING',
    });
    expect(a.isPending, isTrue);
    expect(a.days, 3);
  });

  test('payslip detail splits earnings and deductions from the entry', () {
    final d = PayslipDetail.fromJson({
      'id': '5',
      'netPay': 16500000,
      'periodStart': '2026-11-01',
      'periodEnd': '2026-11-30',
      'entry': {
        'basicSalary': 17000000,
        'workingDays': 21,
        'presentDays': 20.5,
        'grossPay': 18000000,
        'totalDeductions': 1500000,
        'lines': [
          {'name': 'Phụ cấp ăn trưa', 'type': 'EARNING', 'amount': 730000},
          {'name': 'BHXH', 'type': 'DEDUCTION', 'amount': 1500000},
        ],
      },
    });
    expect(d.netPay, 16500000);
    expect(d.presentDays, 20.5);
    expect(d.earnings.single.name, 'Phụ cấp ăn trưa');
    expect(d.deductions.single.amount, 1500000);
  });
}
