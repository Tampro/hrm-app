double _d(Object? v) => (v as num?)?.toDouble() ?? 0;

/// `GET /payroll/me/payslips` item (APP-BE-04). Status GENERATED/DOWNLOADED.
class PayslipSummary {
  PayslipSummary({
    required this.id,
    required this.periodYear,
    required this.periodMonth,
    this.periodStart,
    this.periodEnd,
    this.payDate,
    this.netPay = 0,
    this.status,
  });

  final String id;
  final int periodYear;
  final int periodMonth;
  final String? periodStart;
  final String? periodEnd;
  final String? payDate;
  final double netPay;
  final String? status;

  factory PayslipSummary.fromJson(Map<String, dynamic> json) => PayslipSummary(
        id: '${json['id']}',
        periodYear: (json['periodYear'] as num?)?.toInt() ?? 0,
        periodMonth: (json['periodMonth'] as num?)?.toInt() ?? 0,
        periodStart: json['periodStart'] as String?,
        periodEnd: json['periodEnd'] as String?,
        payDate: json['payDate'] as String?,
        netPay: _d(json['netPay']),
        status: json['status'] as String?,
      );
}

/// A salary component line: EARNING or DEDUCTION.
class PayslipLine {
  PayslipLine({required this.name, required this.type, required this.amount});

  final String name;
  final String type;
  final double amount;

  bool get isDeduction => type == 'DEDUCTION';

  factory PayslipLine.fromJson(Map<String, dynamic> json) => PayslipLine(
        name: (json['name'] as String?) ?? '',
        type: (json['type'] as String?) ?? 'EARNING',
        amount: _d(json['amount']),
      );
}

/// `GET /payroll/me/payslips/{id}`: the payslip and its payroll entry.
class PayslipDetail {
  PayslipDetail({
    required this.id,
    this.runTitle,
    this.periodStart,
    this.periodEnd,
    this.payDate,
    this.netPay = 0,
    this.basicSalary = 0,
    this.workingDays = 0,
    this.presentDays = 0,
    this.paidLeaveDays = 0,
    this.unpaidLeaveDays = 0,
    this.overtimeHours = 0,
    this.overtimeAmount = 0,
    this.grossPay = 0,
    this.totalDeductions = 0,
    this.lopDeduction = 0,
    this.unpaidLeaveDeduction = 0,
    this.loanDeduction = 0,
    this.lines = const [],
  });

  final String id;
  final String? runTitle;
  final String? periodStart;
  final String? periodEnd;
  final String? payDate;
  final double netPay;
  final double basicSalary;
  final int workingDays;
  final double presentDays;
  final double paidLeaveDays;
  final double unpaidLeaveDays;
  final double overtimeHours;
  final double overtimeAmount;
  final double grossPay;
  final double totalDeductions;
  final double lopDeduction;
  final double unpaidLeaveDeduction;
  final double loanDeduction;
  final List<PayslipLine> lines;

  List<PayslipLine> get earnings => lines.where((l) => !l.isDeduction).toList();
  List<PayslipLine> get deductions => lines.where((l) => l.isDeduction).toList();

  factory PayslipDetail.fromJson(Map<String, dynamic> json) {
    final entry = Map<String, dynamic>.from((json['entry'] as Map?) ?? const {});
    return PayslipDetail(
      id: '${json['id']}',
      runTitle: json['runTitle'] as String?,
      periodStart: json['periodStart'] as String?,
      periodEnd: json['periodEnd'] as String?,
      payDate: json['payDate'] as String?,
      netPay: _d(json['netPay'] ?? entry['netPay']),
      basicSalary: _d(entry['basicSalary']),
      workingDays: (entry['workingDays'] as num?)?.toInt() ?? 0,
      presentDays: _d(entry['presentDays']),
      paidLeaveDays: _d(entry['paidLeaveDays']),
      unpaidLeaveDays: _d(entry['unpaidLeaveDays']),
      overtimeHours: _d(entry['overtimeHours']),
      overtimeAmount: _d(entry['overtimeAmount']),
      grossPay: _d(entry['grossPay']),
      totalDeductions: _d(entry['totalDeductions']),
      lopDeduction: _d(entry['lopDeduction']),
      unpaidLeaveDeduction: _d(entry['unpaidLeaveDeduction']),
      loanDeduction: _d(entry['loanDeduction']),
      lines: [
        for (final l in (entry['lines'] as List? ?? const []))
          PayslipLine.fromJson(Map<String, dynamic>.from(l as Map)),
      ],
    );
  }
}
