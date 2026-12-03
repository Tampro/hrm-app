import 'package:attendance/core/device/location_service.dart';
import 'package:attendance/features/attendance/data/attendance_models.dart';
import 'package:attendance/features/attendance/data/attendance_repository.dart';
import 'package:attendance/features/attendance/home_controller.dart';
import 'package:attendance/features/media/data/media_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'attendance_test.dart' show FakeAttendance, FakeLeave;

class _FixedLocation implements LocationService {
  _FixedLocation(this.value);
  final ClockLocation? value;
  @override
  Future<ClockLocation?> current() async => value;
}

void main() {
  setUp(Get.reset);

  test('clock body: GPS with coordinates, MANUAL without', () {
    expect(
      AttendanceRepository.clockBody(
          location: const ClockLocation(latitude: 10.776, longitude: 106.7, accuracyM: 12.5)),
      {'method': 'GPS', 'latitude': 10.776, 'longitude': 106.7, 'accuracyM': 12.5},
    );
    expect(AttendanceRepository.clockBody(), {'method': 'MANUAL'});
  });

  test('clock in sends the position when there is one', () async {
    final attendance = FakeAttendance();
    final c = HomeController(attendance, FakeLeave(), null, null,
        _FixedLocation(const ClockLocation(latitude: 1, longitude: 2)));
    await c.load();
    await c.clockIn();
    expect(attendance.lastLocation!.latitude, 1);
  });

  test('no position (denied / off / timeout) still clocks in as MANUAL', () async {
    final attendance = FakeAttendance();
    final c = HomeController(attendance, FakeLeave(), null, null, _FixedLocation(null));
    await c.load();
    expect(await c.clockIn(), isTrue);
    expect(attendance.lastLocation, isNull);
  });

  test('break toggles start then end on an open record', () async {
    final attendance = FakeAttendance();
    final c = HomeController(attendance, FakeLeave());
    await c.load();
    expect(await c.toggleBreak(), isFalse, reason: 'not clocked in yet');
    await c.clockIn();

    expect(await c.toggleBreak(), isTrue);
    expect(c.today.value!.record!.onBreak, isTrue);
    expect(await c.toggleBreak(), isTrue);
    expect(c.today.value!.record!.onBreak, isFalse);
    expect(c.today.value!.record!.breakHours, 0.5);
    expect((attendance.breakStarts, attendance.breakEnds), (1, 1));
  });

  test('record break fields from RecordDto', () {
    final r = AttendanceRecord.fromJson({
      'id': '42', 'date': '2026-12-03', 'clockIn': '07:01:00', 'clockOut': null,
      'breakStart': '09:00:00', 'breakHours': 1.0,
    });
    expect(r.onBreak, isTrue);
    expect(r.isOpen, isTrue);
    expect(r.breakHours, 1.0);
  });

  test('media file from the real /media/me/files answer', () {
    final f = MediaFile.fromJson({
      'id': '216', 'originalName': 'probe.png', 'displayName': 'probe.png',
      'mimeType': 'image/png', 'sizeBytes': 69,
    });
    expect((f.id, f.name, f.sizeBytes), ('216', 'probe.png', 69));
    expect(MediaRepository.allowedExtensions, containsAll(['jpg', 'png', 'pdf']));
  });
}
