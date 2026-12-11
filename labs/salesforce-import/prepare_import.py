"""
prepare_import.py  (Lesson 12, delegated script)

Plain English: turns the Northstar seed CSVs into files the Salesforce
Data Import Wizard can read. It renames columns to match the Salesforce
field labels (so the wizard auto-maps them), adds the account name and
Northstar account ID to every contact row (so contacts link to the right
account), and writes a small "update test" file that changes 3 accounts'
employee counts. Re-importing that file should UPDATE 3 records, not create 3.

It also splits the contacts into sf_contacts_pass1..N.csv so no file names the
same account twice. The wizard upserts the account columns on every contact row,
and a batch that repeats an external ID fails, which leaves those contacts
unlinked (what broke in the first run). One account per file avoids that.

Run:  python3 labs/salesforce-import/prepare_import.py
Out:  labs/salesforce-import/out/  (3 CSVs). Never hand-edit them; rerun this.
Standard library only.
"""
import csv
from pathlib import Path

HERE = Path(__file__).resolve().parent
SRC = HERE.parent / "northstar-data" / "data"
OUT = HERE / "out"

ACCOUNT_COLS = {  # seed column -> Salesforce field label
    "account_id": "Northstar Account ID", "name": "Account Name",
    "canonical_domain": "Canonical Domain", "industry": "Industry",
    "employee_count": "Employees", "size_band": "Size Band", "region": "Region",
    "owner_id": "Northstar Owner ID", "sdr_id": "Northstar SDR ID",
}
CONTACT_COLS = {
    "person_id": "Northstar Person ID", "first_name": "First Name",
    "last_name": "Last Name", "email": "Email", "title": "Title",
    "persona": "Persona", "consent_status": "Consent Status",
}


def read(name):
    with open(SRC / name, newline="") as f:
        return list(csv.DictReader(f))


def write(name, header, rows):
    with open(OUT / name, "w", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(header)
        w.writerows(rows)
    print(f"wrote {name}: {len(rows)} rows")


def main():
    OUT.mkdir(exist_ok=True)
    accounts, people = read("accounts.csv"), read("people.csv")
    by_id = {a["account_id"]: a for a in accounts}

    write("sf_accounts.csv", list(ACCOUNT_COLS.values()),
          [[a[k] for k in ACCOUNT_COLS] for a in accounts])

    header = list(CONTACT_COLS.values()) + ["Northstar Account ID", "Account Name"]
    rows = []
    for p in people:
        acct = by_id[p["account_id"]]  # KeyError = orphan person: fail loudly
        rows.append([p[k] for k in CONTACT_COLS] + [acct["account_id"], acct["name"]])
    write("sf_contacts.csv", header, rows)

    # pass n = each account's n-th contact, so every file has each account at most once
    passes, seen = {}, {}
    for r in rows:
        n = seen.get(r[-2], 0) + 1
        seen[r[-2]] = n
        passes.setdefault(n, []).append(r)
    for n in sorted(passes):
        write(f"sf_contacts_pass{n}.csv", header, passes[n])

    test = []
    for a in accounts[:3]:  # ACC-0001..0003, +1000 employees each
        row = [a[k] for k in ACCOUNT_COLS]
        row[4] = str(int(a["employee_count"]) + 1000)
        test.append(row)
    write("sf_accounts_update_test.csv", list(ACCOUNT_COLS.values()), test)


if __name__ == "__main__":
    main()
