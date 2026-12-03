import 'package:flutter/painting.dart';

class LeaveTypeRef {
  LeaveTypeRef({required this.id, required this.name, this.color});

  final String id;
  final String name;

  /// `#RRGGBB`
  final String? color;

  Color get colorValue {
    final hex = color?.replaceFirst('#', '');
    final value = hex == null || hex.length != 6 ? null : int.tryParse(hex, radix: 16);
    return Color(0xFF000000 | (value ?? 0x3B82F6));
  }

  factory LeaveTypeRef.fromJson(Map<String, dynamic> json) => LeaveTypeRef(
        id: '${json['id']}',
        name: (json['name'] as String?) ?? '',
        color: json['color'] as String?,
      );
}

/// Balance of one leave type for the year (as of the last HR sync).
class LeaveBalance {
  LeaveBalance({
    required this.leaveType,
    this.allocated = 0,
    this.carriedForward = 0,
    this.adjustment = 0,
    this.total = 0,
    this.used = 0,
    this.available = 0,
  });

  final LeaveTypeRef leaveType;
  final double allocated;
  final double carriedForward;
  final double adjustment;
  final double total;
  final double used;
  final double available;

  factory LeaveBalance.fromJson(Map<String, dynamic> json) {
    double n(String k) => (json[k] as num?)?.toDouble() ?? 0;
    return LeaveBalance(
      leaveType: LeaveTypeRef.fromJson(Map<String, dynamic>.from(json['leaveType'] as Map)),
      allocated: n('allocated'),
      carriedForward: n('carriedForward'),
      adjustment: n('adjustment'),
      total: n('total'),
      used: n('used'),
      available: n('available'),
    );
  }
}

/// PENDING, APPROVED, REJECTED
class LeaveApplicationSummary {
  LeaveApplicationSummary({
    required this.id,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    this.totalDays = 0,
    this.status,
  });

  final String id;
  final LeaveTypeRef leaveType;
  final String startDate;
  final String endDate;
  final int totalDays;
  final String? status;

  factory LeaveApplicationSummary.fromJson(Map<String, dynamic> json) => LeaveApplicationSummary(
        id: '${json['id']}',
        leaveType: LeaveTypeRef.fromJson(Map<String, dynamic>.from(json['leaveType'] as Map)),
        startDate: (json['startDate'] as String?) ?? '',
        endDate: (json['endDate'] as String?) ?? '',
        totalDays: (json['totalDays'] as num?)?.toInt() ?? 0,
        status: json['status'] as String?,
      );
}

/// `GET /attendance/me/leave`
class MyLeave {
  MyLeave({
    required this.year,
    this.balances = const [],
    this.pendingApplications = 0,
    this.recentApplications = const [],
  });

  final int year;
  final List<LeaveBalance> balances;
  final int pendingApplications;

  /// The 5 latest.
  final List<LeaveApplicationSummary> recentApplications;

  factory MyLeave.fromJson(Map<String, dynamic> json) => MyLeave(
        year: (json['year'] as num).toInt(),
        balances: [
          for (final b in (json['balances'] as List? ?? const []))
            LeaveBalance.fromJson(Map<String, dynamic>.from(b as Map)),
        ],
        pendingApplications: (json['pendingApplications'] as num?)?.toInt() ?? 0,
        recentApplications: [
          for (final a in (json['recentApplications'] as List? ?? const []))
            LeaveApplicationSummary.fromJson(Map<String, dynamic>.from(a as Map)),
        ],
      );
}

/// `GET /attendance/me/leave/types` (APP-BE-01): a type I can apply for.
class MyLeaveType {
  MyLeaveType({
    required this.type,
    this.requiresApproval = true,
    this.remainingDays,
  });

  final LeaveTypeRef type;
  final bool requiresApproval;

  /// Null when HR has not synced a balance for this year.
  final double? remainingDays;

  factory MyLeaveType.fromJson(Map<String, dynamic> json) => MyLeaveType(
        type: LeaveTypeRef.fromJson(json),
        requiresApproval: json['requiresApproval'] != false,
        remainingDays: (json['remainingDays'] as num?)?.toDouble(),
      );
}

/// `/attendance/me/leave/applications` item (APP-BE-01). Status PENDING/APPROVED/REJECTED.
class LeaveApplication {
  LeaveApplication({
    required this.id,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    this.days = 0,
    this.reason = '',
    this.status,
    this.managerComments,
    this.employeeName,
    this.attachmentFileId,
    this.attachmentName,
  });

  final String id;

  /// Set on my team's requests (APP-BE-09).
  final String? employeeName;

  /// Kept when editing (APP-BE-14).
  final String? attachmentFileId;
  final String? attachmentName;
  final LeaveTypeRef leaveType;
  final String startDate;
  final String endDate;
  final int days;
  final String reason;
  final String? status;
  final String? managerComments;

  bool get isPending => status == 'PENDING';

  factory LeaveApplication.fromJson(Map<String, dynamic> json) => LeaveApplication(
        id: '${json['id']}',
        leaveType: LeaveTypeRef.fromJson(Map<String, dynamic>.from(json['leaveType'] as Map)),
        startDate: (json['startDate'] as String?) ?? '',
        endDate: (json['endDate'] as String?) ?? '',
        days: (json['days'] as num?)?.toInt() ?? 0,
        reason: (json['reason'] as String?) ?? '',
        status: json['status'] as String?,
        managerComments: json['managerComments'] as String?,
        // Team lists: `name` per the contract, `fullName` as the backend sends today (APP-BE-21).
        employeeName: json['employee'] is Map
            ? ((json['employee'] as Map)['name'] ?? (json['employee'] as Map)['fullName']) as String?
            : null,
        attachmentFileId: json['attachmentFileId']?.toString(),
        attachmentName: json['attachmentName'] as String?,
      );
}
