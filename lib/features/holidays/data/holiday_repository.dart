import '../../../core/network/api_client.dart';
import 'holiday.dart';

/// My holiday calendar (`/org/me/holidays`, any signed-in employee; APP-BE-15).
class HolidayRepository {
  HolidayRepository(this._api);

  final ApiClient _api;

  /// The backend accepts at most 400 days; dates are `YYYY-MM-DD`.
  Future<List<Holiday>> mine({required String from, required String to}) async => [
        for (final h in await _api.get<List<dynamic>>('/org/me/holidays', query: {'from': from, 'to': to}))
          Holiday.fromJson(Map<String, dynamic>.from(h as Map)),
      ];
}
