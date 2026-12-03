"""Seed realistic store-screenshot / reviewer data for one employee in the local ERP.

Company = the one of COMPANY_ADMIN_USER (hrm-app/.env). Only ADDS data; safe to re-run
(every step looks up what already exists first). The employee's password is generated
here and appended to hrm-app/.env as STORE_DEMO_USER / STORE_DEMO_PASSWORD.

    python e2e-mobile/store/seed_demo.py
"""
from __future__ import annotations

import datetime as dt
import pathlib
import random
import secrets
import string
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from _common import ENV_FILE, ApiError, admin_api, get_all, items, load_env, login  # noqa: E402

TODAY = dt.date.today()
YEAR = TODAY.year
EMAIL = "minhanh.nguyen@example.com"
FULL_NAME = "Nguyễn Minh Anh"
APP_TEST_EMPLOYEE_NO = "EMP000022"   # mirror its branch/department/shift/policy
MANAGER_EMPLOYEE_NO = "EMP000001"    # Nguyễn Văn An
HISTORY_FROM = dt.date(YEAR, 10, 1) if TODAY.month >= 11 else TODAY - dt.timedelta(days=60)
PAST_LEAVE = None                    # chosen below: a working day in the previous month
LEAVE_REASON_PAST = "Giải quyết việc gia đình"
LEAVE_REASON_UPCOMING = "Về quê thăm gia đình"
OT_REASON = "Hoàn thành báo cáo doanh số quý"
ANNOUNCEMENTS = [
    ("Lịch nghỉ Tết Dương lịch 2027", 4,
     "Công ty nghỉ Tết Dương lịch vào thứ Sáu, ngày 01/01/2027.",
     "Kính gửi toàn thể nhân viên,\n\nCông ty thông báo lịch nghỉ Tết Dương lịch 2027: nghỉ thứ Sáu ngày "
     "01/01/2027 và đi làm lại vào thứ Hai ngày 04/01/2027. Các bộ phận vui lòng sắp xếp công việc và bàn giao "
     "trước kỳ nghỉ.\n\nChúc mọi người kỳ nghỉ vui vẻ!\nPhòng Hành chính – Nhân sự"),
    ("Chào mừng nhân viên mới tháng 12", 1,
     "Cùng chào đón các đồng nghiệp mới gia nhập công ty trong tháng 12.",
     "Tháng 12 này, công ty hân hạnh chào đón các thành viên mới. Mong mọi người hỗ trợ các bạn hòa nhập "
     "nhanh chóng với môi trường làm việc. Buổi gặp mặt làm quen sẽ diễn ra lúc 16:00 thứ Sáu tuần này tại "
     "phòng họp tầng 3."),
]


def log(msg):
    print(msg, flush=True)


def gen_password() -> str:
    alphabet = string.ascii_letters + string.digits
    core = [secrets.choice(alphabet) for _ in range(14)]
    core += [secrets.choice(string.ascii_uppercase), secrets.choice(string.ascii_lowercase),
             secrets.choice(string.digits), secrets.choice("!@#$%&*")]
    random.SystemRandom().shuffle(core)
    return "".join(core)


def append_env(pairs: dict[str, str]):
    text = ENV_FILE.read_text(encoding="utf-8") if ENV_FILE.exists() else ""
    lines = [f"{k}={v}" for k, v in pairs.items()]
    sep = "" if not text or text.endswith("\n") else "\n"
    ENV_FILE.write_text(text + sep + "\n".join(lines) + "\n", encoding="utf-8")


def working_days(start: dt.date, end: dt.date, off=("SATURDAY", "SUNDAY")):
    names = ["MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY", "SUNDAY"]
    d = start
    while d <= end:
        if names[d.weekday()] not in off:
            yield d
        d += dt.timedelta(days=1)


def step(name):
    def deco(fn):
        def run(*a, **k):
            log(f"\n== {name}")
            try:
                return fn(*a, **k)
            except ApiError as e:
                log(f"  FAILED: {e}")
                return None
        return run
    return deco


# ---------------------------------------------------------------- employee + login
def ensure_employee(admin, env):
    emps = get_all(admin, "/employees")
    by_no = {e.get("employeeNo"): e for e in emps}
    mine = next((e for e in emps if (e.get("email") or "").lower() == EMAIL), None)
    ref = admin.get(f"/employees/{by_no[APP_TEST_EMPLOYEE_NO]['id']}") if APP_TEST_EMPLOYEE_NO in by_no else {}
    temp = None
    if mine:
        log(f"  employee exists: id={mine['id']} {mine.get('employeeNo')}")
        emp = admin.get(f"/employees/{mine['id']}")
    else:
        manager = by_no.get(MANAGER_EMPLOYEE_NO) or (ref.get("reportsTo") or {})
        temp = gen_password()
        profile = {
            "fullName": FULL_NAME, "employeeCode": "KD-0315", "phone": "0912 468 357",
            "dateOfBirth": "1997-08-14", "gender": "FEMALE",
            "branchId": (ref.get("branch") or {}).get("id"),
            "departmentId": (ref.get("department") or {}).get("id"),
            "designationId": (ref.get("designation") or {}).get("id"),
            "dateOfJoining": "2025-03-01", "employmentType": "FULL_TIME", "status": "ACTIVE",
            "shiftId": ref.get("shiftId"), "attendancePolicyId": ref.get("attendancePolicyId"),
            "addressLine1": "25 Nguyễn Thị Minh Khai", "addressLine2": "Phường Bến Nghé, Quận 1",
            "city": "Hồ Chí Minh", "country": "Việt Nam", "postalCode": "700000",
            "emergencyName": "Nguyễn Văn Hùng", "emergencyRelationship": "Bố", "emergencyPhone": "0903 456 789",
            "banking": {"bankName": "Vietcombank", "accountHolderName": "NGUYEN MINH ANH",
                        "accountNumber": "0071000836215", "bankBranch": "Chi nhánh Sài Gòn",
                        "baseSalary": 18000000, "hoursPerDay": 8, "daysPerWeek": 5},
            "reportsToId": manager.get("id"),
        }
        emp = admin.post("/employees", {"email": EMAIL, "password": temp, "profile": profile})
        emp = admin.get(f"/employees/{emp['id']}")
        log(f"  created employee id={emp['id']} {emp.get('employeeNo')} userId={emp.get('userId')}")

    if env.get("STORE_DEMO_USER") and env.get("STORE_DEMO_PASSWORD"):
        log("  credentials already in .env (STORE_DEMO_USER/STORE_DEMO_PASSWORD)")
        return emp, login(env["STORE_DEMO_USER"], env["STORE_DEMO_PASSWORD"])
    if temp is None:
        sys.exit("Employee exists but STORE_DEMO_PASSWORD is not in .env: reset its password manually "
                 "(PUT /employees/{id}/password) and add STORE_DEMO_USER/STORE_DEMO_PASSWORD.")
    final = gen_password()
    from _common import Api
    status, payload = Api().call("POST", "/auth/login", {"username": EMAIL, "password": temp}, raw=True)
    if payload.get("code") == "AUTH_004" or not (payload.get("data") or {}).get("accessToken"):
        Api().call("POST", "/auth/initial-password",
                   {"username": EMAIL, "currentPassword": temp, "newPassword": final})
        log("  first-login password set via /auth/initial-password")
    else:
        final = temp
    append_env({"STORE_DEMO_USER": EMAIL, "STORE_DEMO_PASSWORD": final})
    env["STORE_DEMO_USER"], env["STORE_DEMO_PASSWORD"] = EMAIL, final
    log("  wrote STORE_DEMO_USER / STORE_DEMO_PASSWORD to .env")
    return emp, login(EMAIL, final)


@step("leave balances")
def sync_balances(admin):
    admin.post(f"/attendance/leave/balances/sync?year={YEAR}")
    log(f"  synced {YEAR}")


# ---------------------------------------------------------------- attendance history
@step("attendance history")
def seed_attendance(admin, emp_id, skip_dates):
    existing = {r.get("date") for r in get_all(admin, f"/attendance/records?employeeId={emp_id}", 100)}
    settings = admin.get("/attendance/settings") or {}
    off = tuple(settings.get("weeklyOffDays") or ("SATURDAY", "SUNDAY"))
    rnd = random.Random(emp_id)  # stable pattern
    days = [d for d in working_days(HISTORY_FROM, TODAY - dt.timedelta(days=1), off) if d not in skip_dates]
    late = set(rnd.sample(days[-15:], 2)) if len(days) >= 15 else set()
    added = 0
    for d in days:
        if d.isoformat() in existing:
            continue
        if d in late:
            cin = dt.time(8, rnd.choice([17, 22, 26]))
        else:
            m = rnd.randint(-6, 5)
            cin = (dt.datetime.combine(d, dt.time(8, 0)) + dt.timedelta(minutes=m, seconds=rnd.randint(0, 59))).time()
        cout = (dt.datetime.combine(d, dt.time(17, 0)) + dt.timedelta(minutes=rnd.randint(1, 32))).time()
        admin.post("/attendance/records", {"employeeId": int(emp_id), "date": d.isoformat(),
                                           "clockIn": cin.strftime("%H:%M:%S"), "clockOut": cout.strftime("%H:%M:%S")})
        added += 1
    log(f"  {added} record(s) added, {len(existing)} already there, late days: {sorted(map(str, late))}")


@step("clock in today")
def clock_in(me):
    today = me.get("/attendance/me/today") or {}
    rec = today.get("record") if isinstance(today, dict) else None
    if (rec or today).get("clockIn") if isinstance(rec or today, dict) else False:
        log("  already clocked in today")
        return
    me.post("/attendance/me/clock-in", {"method": "MANUAL", "notes": "Văn phòng HCM"})
    log("  clocked in")


# ---------------------------------------------------------------- leave
@step("leave applications")
def seed_leave(admin, me, emp_id, leave_type_id, past_day, upcoming):
    apps = items(me.get("/attendance/me/leave/applications?size=100"))
    def find(start):
        return next((a for a in apps if a.get("startDate") == start.isoformat()), None)

    past = find(past_day)
    if not past:
        try:
            past = me.post("/attendance/me/leave/applications", {
                "leaveTypeId": leave_type_id, "startDate": past_day.isoformat(), "endDate": past_day.isoformat(),
                "reason": LEAVE_REASON_PAST})
        except ApiError as e:
            log(f"  self-service refused past date ({e.code}); filing as admin")
            past = admin.post("/attendance/leave/applications", {
                "employeeId": int(emp_id), "leaveTypeId": leave_type_id, "startDate": past_day.isoformat(),
                "endDate": past_day.isoformat(), "reason": LEAVE_REASON_PAST})
        log(f"  past leave id={past['id']} {past_day}")
    if past.get("status") not in ("APPROVED",):
        try:
            admin.put(f"/attendance/leave/applications/{past['id']}/approve", {"comments": "Đã duyệt. Chúc em giải quyết việc nhà thuận lợi."})
            log("  past leave approved")
        except ApiError as e:
            log(f"  approve past leave failed: {e}")

    start, end = upcoming
    if not find(start):
        a = me.post("/attendance/me/leave/applications", {
            "leaveTypeId": leave_type_id, "startDate": start.isoformat(), "endDate": end.isoformat(),
            "reason": LEAVE_REASON_UPCOMING})
        log(f"  upcoming leave id={a['id']} {start}..{end} (pending)")
    else:
        log("  upcoming leave already filed")


# ---------------------------------------------------------------- overtime
@step("overtime")
def seed_overtime(admin, me, work_day):
    reqs = items(me.get("/attendance/me/overtime/requests?size=100"))
    req = next((r for r in reqs if r.get("reason") == OT_REASON), None)
    if not req:
        rates = items(me.get("/attendance/me/overtime/rates")) or items(admin.get("/attendance/overtime/rates"))
        rate = next((r for r in rates if "150" in str(r.get("percent")) or "thường" in (r.get("name") or "")), rates[0])
        req = me.post("/attendance/me/overtime/requests", {
            "rateId": int(rate["id"]), "workDate": work_day.isoformat(), "plannedHours": 2, "reason": OT_REASON})
        log(f"  overtime id={req['id']} on {work_day}")
    if req.get("status") != "APPROVED":
        try:
            admin.put(f"/attendance/team/overtime/requests/{req['id']}/approve", {"comments": "Đồng ý."})
            log("  overtime approved")
        except ApiError as e:
            log(f"  approve overtime failed (left pending): {e.code} {e.message}")


# ---------------------------------------------------------------- payroll
@step("salary + payslips")
def seed_payroll(admin, emp_id, months):
    sal = get_all(admin, "/payroll/salaries")
    mine = next((s for s in sal if str((s.get("employee") or {}).get("id")) == str(emp_id)), None)
    if not mine:
        comps = items(admin.get("/payroll/components/options"))
        admin.post("/payroll/salaries", {"employeeId": int(emp_id), "basicSalary": 18000000,
                                         "components": [{"componentId": int(c["id"])} for c in comps
                                                        if c.get("status") == "ACTIVE"],
                                         "status": "ACTIVE", "notes": "Lương theo hợp đồng lao động"})
        log("  salary structure created")
    others = [s["employee"]["id"] for s in get_all(admin, "/payroll/salaries")
              if s.get("status") == "ACTIVE" and str(s["employee"]["id"]) != str(emp_id)]
    runs = get_all(admin, "/payroll/runs")
    for first in months:
        last = (first.replace(day=28) + dt.timedelta(days=4)).replace(day=1) - dt.timedelta(days=1)
        title = f"Lương tháng {first.month:02d}/{first.year}"
        run = next((r for r in runs if r.get("title") == title), None)
        if not run:
            run = admin.post("/payroll/runs", {"title": title, "frequency": "MONTHLY",
                                               "periodStart": first.isoformat(), "periodEnd": last.isoformat(),
                                               "payDate": (last + dt.timedelta(days=5)).isoformat(),
                                               "notes": "Kỳ lương tháng"})
            log(f"  run id={run['id']} {title}")
        if run.get("status") == "DRAFT":
            for o in others:
                admin.post(f"/payroll/runs/{run['id']}/exclusions", {"employeeId": int(o)})
            admin.post(f"/payroll/runs/{run['id']}/process")
            log(f"  processed run {run['id']} (excluded {len(others)} other employee(s))")
        try:
            admin.post(f"/payroll/runs/{run['id']}/generate-payslips")
            log(f"  payslips generated for run {run['id']}")
        except ApiError as e:
            log(f"  generate-payslips: {e.code} {e.message}")


# ---------------------------------------------------------------- announcements
@step("announcements")
def seed_announcements(admin):
    existing = {a.get("title") for a in get_all(admin, "/org/announcements")}
    for title, cat, short, content in ANNOUNCEMENTS:
        if title in existing:
            log(f"  exists: {title}")
            continue
        a = admin.post("/org/announcements", {
            "title": title, "categoryId": cat, "shortDescription": short, "content": content,
            "startDate": (TODAY - dt.timedelta(days=1)).isoformat(), "endDate": dt.date(YEAR + 1, 1, 31).isoformat(),
            "companyWide": True, "featured": cat == 4, "highPriority": False, "status": "ACTIVE"})
        log(f"  created announcement id={a['id']}: {title}")


# ---------------------------------------------------------------- verify
def verify(me):
    log("\n== verify as the employee")
    def show(path, fn):
        try:
            log(f"  {path}: {fn(me.get(path))}")
        except ApiError as e:
            log(f"  {path}: ERROR {e.code} {e.message}")
    show("/employees/me", lambda d: f"{d.get('employeeNo')} {d.get('fullName')} | "
         f"{(d.get('department') or {}).get('name')} / {(d.get('designation') or {}).get('name')} | "
         f"{(d.get('branch') or {}).get('name')} | manager {(d.get('reportsTo') or {}).get('name')}")
    show("/attendance/me/today", lambda d: {k: v for k, v in (d or {}).items() if k in ("status", "clockIn", "clockOut", "record", "shift")})
    for m in sorted({TODAY.replace(day=1), (TODAY.replace(day=1) - dt.timedelta(days=1)).replace(day=1)}):
        show(f"/attendance/me/records?month={m:%Y-%m}", lambda d: f"{len(d.get('days') or [])} day(s), summary {d.get('summary')}")
    show("/attendance/me/leave", lambda d: [(b.get('leaveTypeName') or (b.get('leaveType') or {}).get('name'), b.get('remaining') or b.get('available'))
                                           for b in (d.get('balances') if isinstance(d, dict) else d) or []])
    show("/attendance/me/leave/applications", lambda d: [(a.get("startDate"), a.get("status")) for a in items(d)])
    show("/attendance/me/overtime/requests", lambda d: [(a.get("workDate"), a.get("status")) for a in items(d)])
    show("/payroll/me/payslips", lambda d: [(p.get("periodStart"), p.get("netPay"), p.get("status")) for p in items(d)])
    show("/notifications/me", lambda d: [n.get("title") for n in items(d)][:5])
    show("/org/announcements/my", lambda d: [a.get("title") for a in items(d)])


def main():
    env = load_env()
    admin = admin_api(env)
    emp, me = ensure_employee(admin, env)
    emp_id = emp["id"]

    prev_month = (TODAY.replace(day=1) - dt.timedelta(days=1)).replace(day=1)
    past_leave = next(d for d in working_days(prev_month.replace(day=18), prev_month.replace(day=28)))
    nxt = [d for d in working_days(TODAY + dt.timedelta(days=12), TODAY + dt.timedelta(days=30))]
    upcoming = next((a, b) for a, b in zip(nxt, nxt[1:]) if (b - a).days == 1)
    ot_day = next(d for d in sorted(working_days(TODAY - dt.timedelta(days=7), TODAY - dt.timedelta(days=1)), reverse=True))

    sync_balances(admin)
    seed_attendance(admin, emp_id, {past_leave})
    clock_in(me)
    leave_types = items(me.get("/attendance/me/leave/types")) or items(admin.get("/attendance/leave/types/options"))
    annual = next((t for t in leave_types if "năm" in (t.get("name") or "").lower()), leave_types[0])
    seed_leave(admin, me, emp_id, int(annual["id"]), past_leave, upcoming)
    seed_overtime(admin, me, ot_day)
    months = [(prev_month - dt.timedelta(days=1)).replace(day=1), prev_month]
    seed_payroll(admin, emp_id, months)
    seed_announcements(admin)
    verify(me)


if __name__ == "__main__":
    main()
