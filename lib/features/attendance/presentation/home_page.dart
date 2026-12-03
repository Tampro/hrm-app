import 'package:action_slider/action_slider.dart';
import 'package:attendance/core/device/location_service.dart';
import 'package:attendance/features/approvals/presentation/approvals_page.dart';
import 'package:attendance/features/overtime/presentation/overtime_page.dart';
import 'package:attendance/features/ai_chat/presentation/ai_chat_page.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/core/ui/test_ids.dart';
import 'package:attendance/features/attendance/data/attendance_models.dart';
import 'package:attendance/features/attendance/data/attendance_repository.dart';
import 'package:attendance/features/attendance/home_controller.dart';
import 'package:attendance/features/auth/session_controller.dart';
import 'package:attendance/features/holidays/data/holiday_repository.dart';
import 'package:attendance/features/holidays/presentation/holidays_page.dart';
import 'package:attendance/features/leave/data/leave_models.dart';
import 'package:attendance/features/notifications/data/notification_repository.dart';
import 'package:attendance/features/leave/data/leave_repository.dart';
import 'package:attendance/features/leave/presentation/leave_apply_page.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:attendance/features/notifications/presentation/notifications_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Home tab: who I am, today's shift, clock in/out, leave balances.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeController c;

  @override
  void initState() {
    super.initState();
    c = Get.put(HomeController(
      Get.find<AttendanceRepository>(),
      Get.find<LeaveRepository>(),
      Get.find<NotificationRepository>(),
      Get.find<HolidayRepository>(),
      Get.find<LocationService>(),
    ))
      ..showMessage = showError;
  }

  @override
  void dispose() {
    Get.delete<HomeController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: TestId(TestIds.homeUserName,
              child: Obx(() => Text(Get.find<SessionController>().displayName))),
          subtitle: TestId(TestIds.homeUserSubtitle, child: Obx(() {
            final session = Get.find<SessionController>();
            final e = session.employee.value;
            return Text(e?.designation?.name ?? e?.email ?? session.user.value?.username ?? '');
          })),
          trailing: TestId(
            TestIds.homeBell,
            child: InkWell(
              onTap: () async {
                await Get.to(() => const NotificationsPage());
                c.refreshUnread();
              },
              child: Obx(() => Badge(
                    isLabelVisible: c.unread.value > 0,
                    label: TestId(TestIds.homeUnreadBadge, child: Text('${c.unread.value}')),
                    child: const Icon(Icons.notifications),
                  )),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: c.load,
        child: Obx(() {
          final today = c.today.value;
          if (today == null) {
            return ListView(children: [
              const SizedBox(height: 120),
              if (c.loading.value) const Center(child: CircularProgressIndicator()),
              if (c.error.value != null)
                _ErrorBox(message: c.error.value!, onRetry: c.load, retryLabel: l.retry),
            ]);
          }
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              _ShiftCard(shift: today.shift, l: l),
              if (c.nextHoliday.value != null)
                TestId(
                  TestIds.homeNextHoliday,
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.celebration),
                      title: Text(l.upcomingHolidays),
                      subtitle: Text('${c.nextHoliday.value!.name} · ${c.nextHoliday.value!.startDate}'),
                      trailing: Text(l.seeAll),
                      onTap: () => Get.to(() => const HolidaysPage()),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _clockCard(context, l, today, checkIn: true)),
                  const SizedBox(width: 10),
                  Expanded(child: _clockCard(context, l, today, checkIn: false)),
                ],
              ),
              if (today.record != null && (today.record!.isOpen || today.record!.breakHours > 0))
                Padding(padding: const EdgeInsets.only(top: 10), child: _breakCard(l, today.record!)),
              const SizedBox(height: 10),
              TestId(
                TestIds.homeOvertime,
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.more_time),
                    title: Text(l.overtime),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Get.to(() => const OvertimePage()),
                  ),
                ),
              ),
              if (Get.find<SessionController>().user.value?.can('AI_KNOWLEDGE_USE') ?? false)
                TestId(
                  TestIds.homeAi,
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.smart_toy_outlined),
                      title: Text(l.aiAssistant),
                      subtitle: Text(l.aiSubtitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Get.to(() => const AiChatPage()),
                    ),
                  ),
                ),
              if (canApproveTeam(Get.find<SessionController>()))
                TestId(
                  TestIds.homeApprovals,
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.fact_check),
                      title: Text(l.approvals),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        await Get.to(() => const ApprovalsPage());
                        c.load();
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              _LeaveSection(leave: c.leave.value, l: l),
              const SizedBox(height: 80),
            ],
          );
        }),
      ),
      floatingActionButton: TestId(
        TestIds.homeApplyLeave,
        child: FloatingActionButton.extended(
          onPressed: () async {
            final sent = await Get.to<bool>(() => const LeaveApplyPage());
            if (sent == true) c.load();
          },
          backgroundColor: const Color.fromARGB(255, 146, 122, 149),
          label: Text(l.applyLeave,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  /// Break (APP-BE-07): start/end while clocked in; total of the day.
  Widget _breakCard(AppLocalizations l, AttendanceRecord record) {
    String hours(double h) => h == h.roundToDouble() ? h.toInt().toString() : h.toStringAsFixed(2);
    return TestId(
      TestIds.homeBreak,
      child: Card(
        child: ListTile(
          leading: Icon(record.onBreak ? Icons.free_breakfast : Icons.coffee_outlined),
          title: Text(l.breakTime),
          subtitle: Text(record.onBreak
              ? l.onBreakSince(shortTime(record.breakStart) ?? '')
              : l.breakTotal(hours(record.breakHours))),
          trailing: record.isOpen
              ? TestId(
                  TestIds.homeBreakButton,
                  child: Obx(() => FilledButton.tonal(
                        onPressed: c.breaking.value ? null : c.toggleBreak,
                        child: Text(record.onBreak ? l.endBreak : l.startBreak),
                      )),
                )
              : null,
        ),
      ),
    );
  }

  Widget _clockCard(BuildContext context, AppLocalizations l, TodayAttendance today,
      {required bool checkIn}) {
    final record = today.record;
    final time = shortTime(checkIn ? record?.clockIn : record?.clockOut);
    final enabled = checkIn ? today.canClockIn : today.canClockOut;
    final flag = checkIn
        ? (record?.late == true ? l.late : null)
        : (record?.autoClockedOut == true
            ? l.autoClockedOut
            : record?.earlyDeparture == true
                ? l.earlyDeparture
                : null);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.primary,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(checkIn ? Icons.login : Icons.logout),
            const SizedBox(width: 6),
            Text(checkIn ? l.checkIn : l.checkOut,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          ]),
          const SizedBox(height: 6),
          TestId(
            checkIn ? TestIds.homeCheckInTime : TestIds.homeCheckOutTime,
            child: Text(time ?? '--:--',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
          ),
          SizedBox(
            height: 20,
            child: flag == null
                ? null
                : Text(flag, style: const TextStyle(color: Colors.redAccent)),
          ),
          const SizedBox(height: 8),
          TestId(
            checkIn ? TestIds.homeCheckInSlider : TestIds.homeCheckOutSlider,
            child: Opacity(
              opacity: enabled ? 1 : 0.4,
              child: IgnorePointer(
                ignoring: !enabled,
                child: ActionSlider.standard(
                  height: 44,
                  sliderBehavior: SliderBehavior.stretch,
                  child: Text(checkIn ? l.slideToCheckIn : l.slideToCheckOut,
                      style: const TextStyle(fontSize: 12)),
                  action: (controller) async {
                    controller.loading();
                    final ok = checkIn ? await c.clockIn() : await c.clockOut();
                    if (!ok) {
                      controller.reset();
                      return;
                    }
                    controller.success();
                    final at = shortTime(checkIn
                            ? c.today.value?.record?.clockIn
                            : c.today.value?.record?.clockOut) ??
                        '';
                    showError(checkIn ? l.checkedInAt(at) : l.checkedOutAt(at));
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShiftCard extends StatelessWidget {
  const _ShiftCard({required this.shift, required this.l});

  final Shift? shift;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) => TestId(
        TestIds.homeShift,
        child: Card(
          color: const Color.fromARGB(255, 243, 240, 240),
          child: ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(shift?.name ?? l.shift),
            subtitle: Text(shift?.hours ?? l.noShift),
          ),
        ),
      );
}

class _LeaveSection extends StatelessWidget {
  const _LeaveSection({required this.leave, required this.l});

  final MyLeave? leave;
  final AppLocalizations l;

  String _days(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  Widget build(BuildContext context) {
    final data = leave;
    if (data == null) return const SizedBox.shrink();
    return TestId(
      TestIds.homeLeaveBalances,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.leaveBalance('${data.year}'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          if (data.pendingApplications > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l.pendingApplications('${data.pendingApplications}')),
            ),
          const SizedBox(height: 8),
          if (data.balances.isEmpty) Text(l.noLeaveBalance),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final b in data.balances)
                Container(
                  width: (MediaQuery.of(context).size.width - 46) / 2,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: b.leaveType.colorValue, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.leaveType.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(l.daysOf(_days(b.available), _days(b.total)),
                          style: const TextStyle(fontSize: 18)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.onRetry, required this.retryLabel});

  final String message;
  final VoidCallback onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) => TestId(
        TestIds.homeError,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(message, textAlign: TextAlign.center),
          ),
          TextButton(onPressed: onRetry, child: Text(retryLabel)),
        ]),
      );
}
