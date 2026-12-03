/// An overtime pay rate set by HR, e.g. "Ngày thường 150%" (APP-BE-13).
class OvertimeRate {
  OvertimeRate({required this.id, required this.name, required this.percent, this.active = true});

  final String id;
  final String name;

  /// Multiplier of the normal hourly rate, in percent (150 = ×1.5).
  final double percent;
  final bool active;

  factory OvertimeRate.fromJson(Map<String, dynamic> json) => OvertimeRate(
        id: '${json['id']}',
        name: (json['name'] as String?) ?? '',
        percent: (json['percent'] as num?)?.toDouble() ?? 0,
        active: json['active'] != false,
      );
}

/// `RequestDto`: an overtime request. Status PENDING/APPROVED/REJECTED.
class OvertimeRequest {
  OvertimeRequest({
    required this.id,
    required this.workDate,
    required this.plannedHours,
    this.employeeName,
    this.rate,
    this.actualHours,
    this.reason = '',
    this.status,
    this.managerComments,
  });

  final String id;
  final String? employeeName;
  final OvertimeRate? rate;
  final String workDate;
  final double plannedHours;
  final double? actualHours;
  final String reason;
  final String? status;
  final String? managerComments;

  bool get isPending => status == 'PENDING';

  factory OvertimeRequest.fromJson(Map<String, dynamic> json) => OvertimeRequest(
        id: '${json['id']}',
        employeeName: json['employee'] is Map ? (json['employee'] as Map)['name'] as String? : null,
        rate: json['rate'] is Map ? OvertimeRate.fromJson(Map<String, dynamic>.from(json['rate'] as Map)) : null,
        workDate: (json['workDate'] as String?) ?? '',
        plannedHours: (json['plannedHours'] as num?)?.toDouble() ?? 0,
        actualHours: (json['actualHours'] as num?)?.toDouble(),
        reason: (json['reason'] as String?) ?? '',
        status: json['status'] as String?,
        managerComments: json['managerComments'] as String?,
      );
}

/// Hours 0.25–24, the backend's limits.
bool validOvertimeHours(double? h) => h != null && h >= 0.25 && h <= 24;
