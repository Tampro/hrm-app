"""Remove the leading "DEMO " prefix from names of the store-demo company's data.

Company = the one of COMPANY_ADMIN_USER (credentials read from hrm-app/.env).
Only the name changes (plus a leading "DEMO " in an announcement's content);
every other field is sent back as read and checked again after the update.

    python e2e-mobile/store/rename_demo_prefix.py            # dry run (default)
    python e2e-mobile/store/rename_demo_prefix.py --apply    # backup + apply
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from _common import ApiError, admin_api, get_all, load_env  # noqa: E402

PREFIX = "DEMO "
SKIP_EMPLOYEE_NOS = {"EMP000022"}  # app e2e test employee

# label, list path, item path, name field, PUT body keys
TYPES = [
    ("branch", "/org/branches", "/org/branches/{id}", "name",
     ["name", "address", "city", "state", "country", "postalCode", "phone", "email", "status"]),
    ("department", "/org/departments", "/org/departments/{id}", "name",
     ["name", "branchId", "description", "status"]),
    ("designation", "/org/designations", "/org/designations/{id}", "name",
     ["name", "departmentId", "description", "status"]),
    ("shift", "/attendance/shifts", "/attendance/shifts/{id}", "name",
     ["name", "description", "startTime", "endTime", "breakDurationMinutes", "breakStartTime",
      "breakEndTime", "gracePeriodMinutes", "nightShift", "status"]),
    ("leave-type", "/attendance/leave/types", "/attendance/leave/types/{id}", "name",
     ["name", "description", "maxDaysPerYear", "paid", "color", "status"]),
    ("leave-policy", "/attendance/leave/policies", "/attendance/leave/policies/{id}", "name",
     ["name", "description", "leaveTypeId", "carryForwardLimit", "minDaysPerApplication",
      "maxDaysPerApplication", "requiresApproval", "status"]),
    ("attendance-policy", "/attendance/policies", "/attendance/policies/{id}", "name",
     ["name", "description", "lateArrivalGraceMinutes", "earlyDepartureGraceMinutes",
      "halfDayThresholdHours", "overtimeRatePerHour", "status"]),
    ("holiday", "/org/holidays", "/org/holidays/{id}", "name",
     ["name", "categoryId", "startDate", "endDate", "description", "branchIds", "isPaid", "calendarSync"]),
    ("overtime-rate", "/attendance/overtime/rates", "/attendance/overtime/rates/{id}", "name",
     ["name", "percent", "active"]),
    ("announcement", "/org/announcements", "/org/announcements/{id}", "title",
     ["title", "categoryId", "shortDescription", "content", "startDate", "endDate", "attachmentIds",
      "featured", "highPriority", "companyWide", "branchIds", "departmentIds", "status"]),
    ("employee", "/employees", "/employees/{id}", "fullName",
     ["fullName", "employeeCode", "phone", "dateOfBirth", "gender", "profileImageId", "branchId",
      "departmentId", "designationId", "dateOfJoining", "employmentType", "status", "shiftId",
      "attendancePolicyId", "addressLine1", "addressLine2", "city", "state", "country", "postalCode",
      "emergencyName", "emergencyRelationship", "emergencyPhone", "banking", "reportsToId",
      "dateOfLeaving"]),
]


def _id(v):
    try:
        return int(v)
    except (TypeError, ValueError):
        return v


def body_from(detail: dict, keys: list[str]) -> dict:
    """Rebuild the PUT body from a GET detail (nested {id,name} -> xxxId)."""
    out = {}
    for k in keys:
        if k in detail:
            v = detail[k]
            out[k] = _id(v) if k.endswith("Id") else v
        elif k.endswith("Ids"):
            base = detail.get(k[:-3] + "s")
            if base is None and k == "attachmentIds":
                base = detail.get("attachments")
            out[k] = [_id(x["id"]) for x in (base or [])]
        elif k.endswith("Id") and isinstance(detail.get(k[:-2]), dict):
            out[k] = _id(detail[k[:-2]].get("id"))
        elif k.endswith("Id"):
            out[k] = None
        else:
            out[k] = None
    return out


def strip(s):
    return s[len(PREFIX):] if isinstance(s, str) and s.startswith(PREFIX) else s


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apply", action="store_true", help="really rename (default: dry run)")
    args = ap.parse_args()

    api = admin_api(load_env())
    plan, skipped = [], []
    for label, list_path, item_path, field, keys in TYPES:
        rows = get_all(api, list_path)
        names = {r.get(field) for r in rows}
        for r in rows:
            old = r.get(field) or ""
            if label == "employee" and r.get("employeeNo") in SKIP_EMPLOYEE_NOS:
                continue
            if not old.startswith(PREFIX):
                if "DEMO" in old:
                    skipped.append(f"{label} {r['id']}: '{old}' has DEMO but not as leading prefix")
                continue
            new = strip(old)
            if new in names:
                skipped.append(f"{label} {r['id']}: '{old}' -> '{new}' collides with an existing name")
                continue
            plan.append((label, item_path.format(id=r["id"]), field, keys, r["id"], old, new))

    for label, _, _, _, rid, old, new in plan:
        print(f"{label} {rid}: {old} → {new}")
    for s in skipped:
        print("SKIP", s)
    if not plan:
        print("Nothing to rename.")
        return
    if not args.apply:
        print(f"\nDry run: {len(plan)} record(s). Re-run with --apply to rename.")
        return

    backup = []
    for label, path, *_ in plan:
        backup.append({"type": label, "path": path, "before": api.get(path)})
    stamp = dt.datetime.now().strftime("%Y%m%d-%H%M%S")
    bfile = pathlib.Path(__file__).parent / f"rename_backup_{stamp}.json"
    bfile.write_text(json.dumps(backup, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"\nBackup: {bfile}")

    counts: dict[str, int] = {}
    for (label, path, field, keys, rid, old, new), b in zip(plan, backup):
        before = b["before"]
        body = body_from(before, keys)
        body[field] = new
        if label == "announcement":
            body["content"] = strip(body.get("content"))
        try:
            api.put(path, body)
        except ApiError as e:
            print(f"FAILED {label} {rid}: {e}")
            continue
        after = body_from(api.get(path), keys)
        diff = {k: (body.get(k), after.get(k)) for k in keys if body.get(k) != after.get(k)}
        if diff:
            sys.exit(f"STOP: {label} {rid} changed unexpectedly after update: {diff}")
        counts[label] = counts.get(label, 0) + 1
        print(f"renamed {label} {rid}: {old} → {new}")
    print("\nRenamed per type:", counts)


if __name__ == "__main__":
    main()
