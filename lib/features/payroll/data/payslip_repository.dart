import '../../../core/network/api_client.dart';
import 'payslip_models.dart';

/// My payslips (`/payroll/me/payslips`, permission PAYROLL_SELF, APP-BE-04).
class PayslipRepository {
  PayslipRepository(this._api);

  final ApiClient _api;

  /// Newest first; [year] filters by pay period.
  Future<List<PayslipSummary>> mine({int? year, int size = 50}) async {
    final page = await _api.get<Map<String, dynamic>>('/payroll/me/payslips',
        query: {'size': size, if (year != null) 'year': year});
    return [
      for (final p in (page['content'] as List? ?? const []))
        PayslipSummary.fromJson(Map<String, dynamic>.from(p as Map)),
    ];
  }

  Future<PayslipDetail> detail(String id) async =>
      PayslipDetail.fromJson(await _api.get<Map<String, dynamic>>('/payroll/me/payslips/$id'));
}
