/// `{id, name}` reference used by the employee profile.
class NamedRef {
  NamedRef(this.id, this.name);

  final String id;
  final String name;

  static NamedRef? fromJson(Object? json) => json is Map
      ? NamedRef('${json['id']}', (json['name'] as String?) ?? '')
      : null;
}

/// `GET /employees/me`: my own employee profile.
class Employee {
  Employee({
    required this.id,
    required this.employeeNo,
    required this.fullName,
    this.email,
    this.phone,
    this.dateOfBirth,
    this.gender,
    this.profileImageUrl,
    this.branch,
    this.department,
    this.designation,
    this.reportsTo,
    this.dateOfJoining,
    this.employmentType,
    this.status,
    this.address,
  });

  final String id;
  final String employeeNo;
  final String fullName;
  final String? email;
  final String? phone;
  final String? dateOfBirth;
  final String? gender;
  final String? profileImageUrl;
  final NamedRef? branch;
  final NamedRef? department;
  final NamedRef? designation;
  final NamedRef? reportsTo;
  final String? dateOfJoining;

  /// FULL_TIME, PART_TIME, CONTRACT, INTERN, TEMPORARY
  final String? employmentType;

  /// ACTIVE, INACTIVE, PROBATION, TERMINATED
  final String? status;
  final String? address;

  factory Employee.fromJson(Map<String, dynamic> json) {
    final address = [
      json['addressLine1'],
      json['addressLine2'],
      json['city'],
      json['state'],
      json['country'],
    ].whereType<String>().where((s) => s.isNotEmpty).join(', ');
    return Employee(
      id: '${json['id']}',
      employeeNo: (json['employeeNo'] as String?) ?? '',
      fullName: (json['fullName'] as String?) ?? '',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      dateOfBirth: json['dateOfBirth'] as String?,
      gender: json['gender'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
      branch: NamedRef.fromJson(json['branch']),
      department: NamedRef.fromJson(json['department']),
      designation: NamedRef.fromJson(json['designation']),
      reportsTo: NamedRef.fromJson(json['reportsTo']),
      dateOfJoining: json['dateOfJoining'] as String?,
      employmentType: json['employmentType'] as String?,
      status: json['status'] as String?,
      address: address.isEmpty ? null : address,
    );
  }
}

/// `GET /employees/me/documents` item (APP-BE-05). Links are time-limited.
class EmployeeDocument {
  EmployeeDocument({
    required this.id,
    required this.fileName,
    this.documentType,
    this.viewUrl,
    this.downloadUrl,
    this.expiryDate,
    this.expired = false,
    this.verified = false,
  });

  final String id;
  final String fileName;
  final String? documentType;
  final String? viewUrl;
  final String? downloadUrl;
  final String? expiryDate;
  final bool expired;
  final bool verified;

  factory EmployeeDocument.fromJson(Map<String, dynamic> json) => EmployeeDocument(
        id: '${json['id']}',
        fileName: (json['fileName'] as String?) ?? '',
        documentType: json['documentType'] is Map ? (json['documentType'] as Map)['name'] as String? : null,
        viewUrl: json['viewUrl'] as String?,
        downloadUrl: json['downloadUrl'] as String?,
        expiryDate: json['expiryDate'] as String?,
        expired: json['expired'] == true,
        verified: json['verified'] == true,
      );
}

/// Letters the company generates for me (`GET /employees/me/letters/{type}`).
enum LetterType { JOINING_LETTER, EXPERIENCE_CERTIFICATE, NOC }
