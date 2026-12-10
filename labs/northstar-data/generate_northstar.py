"""
generate_northstar.py  (Lesson 11, delegated script)

Plain English: builds the fake Northstar Cloud Security dataset as CSV files.
It uses a fixed seed and a fixed "as of" date, so every run produces exactly
the same rows. Change SEED and you get a different, but still repeatable, world.

Run:   python3 labs/northstar-data/generate_northstar.py          (writes labs/northstar-data/data/)
Check: python3 labs/northstar-data/generate_northstar.py --check    (runs twice, compares hashes)

Standard library only. All companies, people and URLs are fictional (.example).
"""
import csv, hashlib, random, sys, tempfile
from datetime import datetime, timedelta
from pathlib import Path

SEED = 11
AS_OF = datetime(2026, 12, 1)          # the dataset's "today"
START = AS_OF - timedelta(days=120)    # history window
OUT = Path(__file__).resolve().parent / "data"

N_ACCOUNTS, PEOPLE_PER_ACCT = 50, (2, 6)

FIRST = ["Ava","Ben","Chloe","Dev","Elena","Femi","Grace","Hiro","Isla","Jon","Kira","Leo",
         "Maya","Nate","Omar","Priya","Quinn","Rosa","Sam","Tara","Uma","Victor","Wen","Yara","Zane"]
LAST = ["Abara","Brandt","Castillo","Dorsey","Eklund","Farah","Gupta","Holm","Ito","Jensen",
        "Kowal","Lindqvist","Moreau","Nakamura","Okafor","Patel","Quist","Reyes","Sato","Tran"]
NAME_A = ["Blue","Iron","Summit","Harbor","Vector","Cedar","Apex","Lumen","North","Granite",
          "Silver","Beacon","Atlas","Pioneer","Crescent","Falcon","Meridian","Orbit","Quarry","Ridge"]
NAME_B = ["Health","Bank","Logistics","Retail","Energy","Labs","Insurance","Media","Foods","Systems"]
INDUSTRY = {"Health":"Healthcare","Bank":"Financial Services","Logistics":"Transportation",
            "Retail":"Retail","Energy":"Energy","Labs":"Life Sciences","Insurance":"Insurance",
            "Media":"Media","Foods":"Consumer Goods","Systems":"Technology"}
REGIONS = ["AMER-West","AMER-East","AMER-Central","EMEA","APAC"]
PERSONAS = [("CISO","Security Leader"),("VP Information Security","Security Leader"),
            ("Director of IAM","Identity Owner"),("IAM Engineer","Identity Practitioner"),
            ("Director of IT","IT Leader"),("GRC Manager","Compliance"),("CIO","IT Leader")]
SIGNAL_TYPES = [("new_security_leader",90),("identity_job_post",45),("funding_round",120),
                ("acquisition",180),("tech_stack_change",60)]   # (type, days until expiry)
SOURCES = ["demo_request","content_download","webinar","contact_us"]
STAGES = ["Discovery","Evaluation","Proposal","Negotiation","Closed Won","Closed Lost"]
USERS = [("USR-01","Alex Rivera","SDR","AMER-West"),("USR-02","Bea Collins","SDR","AMER-East"),
         ("USR-03","Chris Ng","SDR","AMER-Central"),("USR-04","Dana Okoye","SDR","EMEA"),
         ("USR-05","Eli Park","SDR","APAC"),("USR-06","Fran Weiss","AE","AMER"),
         ("USR-07","Gabe Lund","AE","AMER"),("USR-08","Hana Mori","AE","EMEA/APAC"),
         ("USR-09","Ivy Shah","Demand Gen",""),("USR-10","Jo Brennan","Marketing Ops","")]
SDR_BY_REGION = {"AMER-West":"USR-01","AMER-East":"USR-02","AMER-Central":"USR-03",
                 "EMEA":"USR-04","APAC":"USR-05"}

def ts(rng, lo=START, hi=AS_OF):
    return lo + timedelta(seconds=rng.randint(0, int((hi - lo).total_seconds())))

def iso(d):
    return d.strftime("%Y-%m-%dT%H:%M:%SZ")

def build(seed):
    rng = random.Random(seed)
    T = {k: [] for k in ["users","accounts","account_domains","people","signals",
                         "inbound_events","meetings","opportunities"]}
    T["users"] = [dict(user_id=u, name=n, role=r, region=g) for u, n, r, g in USERS]

    names = rng.sample([(a, b) for a in NAME_A for b in NAME_B], N_ACCOUNTS)
    for i, (a, b) in enumerate(names, 1):
        aid, region = f"ACC-{i:04d}", rng.choice(REGIONS)
        dom = f"{a}{b}".lower() + ".example"
        emp = rng.choice([150, 400, 900, 2500, 6000, 15000]) + rng.randint(0, 99)
        T["accounts"].append(dict(account_id=aid, name=f"{a} {b}", canonical_domain=dom,
            industry=INDUSTRY[b], employee_count=emp,
            size_band="Enterprise" if emp >= 2000 else "Mid-Market",
            region=region, owner_id=("USR-08" if region in ("EMEA","APAC") else rng.choice(["USR-06","USR-07"])),
            sdr_id=SDR_BY_REGION[region]))
        T["account_domains"].append(dict(domain=dom, account_id=aid, is_canonical="true"))
        if rng.random() < 0.3:   # acquired brand or old domain: an alias, not a new account
            T["account_domains"].append(dict(domain=f"{a.lower()}-{b.lower()}.example",
                                             account_id=aid, is_canonical="false"))

    pid = 0
    for acc in T["accounts"]:
        for _ in range(rng.randint(*PEOPLE_PER_ACCT)):
            pid += 1
            f, l = rng.choice(FIRST), rng.choice(LAST)
            title, persona = rng.choice(PERSONAS)
            T["people"].append(dict(person_id=f"PER-{pid:04d}", account_id=acc["account_id"],
                first_name=f, last_name=l, email=f"{f}.{l}{pid}@{acc['canonical_domain']}".lower(),
                title=title, persona=persona,
                consent_status=rng.choices(["opted_in","unknown","unsubscribed"], [5, 4, 1])[0],
                created_at=iso(ts(rng, START - timedelta(days=365), START))))

    sid = 0
    for acc in T["accounts"]:
        for _ in range(rng.choices([0, 1, 2, 3, 5], [2, 4, 3, 2, 1])[0]):   # many signals, one account
            sid += 1
            typ, life = rng.choice(SIGNAL_TYPES)
            seen = ts(rng)
            T["signals"].append(dict(signal_id=f"SIG-{sid:04d}", account_id=acc["account_id"],
                type=typ, observed_at=iso(seen), expires_at=iso(seen + timedelta(days=life)),
                source_url=f"https://news.example/{acc['canonical_domain'].split('.')[0]}/{typ}-{sid}",
                confidence=round(rng.uniform(0.5, 0.98), 2)))

    aliases = [d for d in T["account_domains"] if d["is_canonical"] == "false"]
    events = []
    for n in range(1, 121):
        p = rng.choice(T["people"])
        email, kind = p["email"], "known"
        roll = rng.random()
        if roll < 0.06:     # brand-new person, not in people.csv yet
            acc = rng.choice(T["accounts"])
            email, kind = f"new.lead{n}@{acc['canonical_domain']}", "unknown_person"
        elif roll < 0.10 and aliases:   # known account, submitted from an alias domain
            al = rng.choice(aliases)
            email, kind = f"{p['first_name']}.{p['last_name']}@{al['domain']}".lower(), "alias_domain"
        elif roll < 0.16:   # same person, different capitalization
            email, kind = email.title(), "case_variant"
        events.append(dict(event_id=f"EVT-{n:05d}", occurred_at=iso(ts(rng)),
            source=rng.choices(SOURCES, [3, 4, 2, 1])[0], person_ref=email,
            free_text=rng.choice(["", "Evaluating SSO for 2027", "Need MFA for contractors",
                                  "Audit finding on access reviews", "Just researching"]),
            _kind=kind))
    events.sort(key=lambda e: e["occurred_at"])
    for e in rng.sample(events, 3):   # webhook replays: identical event_id delivered twice
        events.append(dict(e))
    T["inbound_events"] = events

    by_email = {p["email"]: p for p in T["people"]}
    mid = 0
    for e in events[:120]:
        p = by_email.get(e["person_ref"])
        if p and e["source"] in ("demo_request", "contact_us") and rng.random() < 0.55:
            mid += 1
            booked = datetime.strptime(e["occurred_at"], "%Y-%m-%dT%H:%M:%SZ") + timedelta(hours=rng.randint(2, 72))
            acc = next(a for a in T["accounts"] if a["account_id"] == p["account_id"])
            T["meetings"].append(dict(meeting_id=f"MTG-{mid:04d}", account_id=p["account_id"],
                person_id=p["person_id"], booked_by=acc["sdr_id"], source=e["source"],
                event_id=e["event_id"], booked_at=iso(booked),
                status="scheduled" if booked > AS_OF - timedelta(days=3) else rng.choice(["held","held","held","no_show"])))
    for _ in range(10):   # outbound meetings: no inbound event behind them
        mid += 1
        p = rng.choice(T["people"])
        acc = next(a for a in T["accounts"] if a["account_id"] == p["account_id"])
        T["meetings"].append(dict(meeting_id=f"MTG-{mid:04d}", account_id=p["account_id"],
            person_id=p["person_id"], booked_by=acc["sdr_id"], source="outbound", event_id="",
            booked_at=iso(ts(rng)), status=rng.choice(["held","held","no_show"])))

    oid = 0
    for m in T["meetings"]:
        if m["status"] == "held" and rng.random() < 0.6:
            oid += 1
            acc = next(a for a in T["accounts"] if a["account_id"] == m["account_id"])
            stage = rng.choices(STAGES, [4, 3, 2, 1, 1, 1])[0]
            T["opportunities"].append(dict(opp_id=f"OPP-{oid:04d}", account_id=m["account_id"],
                stage=stage, amount=rng.choice([45000, 80000, 120000, 250000, 400000]),
                ae_id=acc["owner_id"], source=m["source"], source_meeting_id=m["meeting_id"],
                created_at=iso(datetime.strptime(m["booked_at"], "%Y-%m-%dT%H:%M:%SZ") + timedelta(days=rng.randint(1, 10))),
                next_step="" if stage.startswith("Closed") else rng.choice(
                    ["Technical deep dive", "Security review", "Pricing call", "Exec sponsor meeting"])))
    return T

def write(T, out):
    out.mkdir(parents=True, exist_ok=True)
    for name, rows in T.items():
        cols = [c for c in rows[0] if not c.startswith("_")]
        with open(out / f"{name}.csv", "w", newline="") as fh:
            w = csv.DictWriter(fh, fieldnames=cols, extrasaction="ignore", lineterminator="\n")
            w.writeheader(); w.writerows(rows)

def digest(out):
    return {p.name: hashlib.sha256(p.read_bytes()).hexdigest()[:12] for p in sorted(out.glob("*.csv"))}

if __name__ == "__main__":
    if "--check" in sys.argv:
        with tempfile.TemporaryDirectory() as a, tempfile.TemporaryDirectory() as b:
            write(build(SEED), Path(a)); write(build(SEED), Path(b))
            same = digest(Path(a)) == digest(Path(b))
            print("PASS: two runs identical" if same else "FAIL: runs differ"); sys.exit(0 if same else 1)
    T = build(SEED); write(T, OUT)
    for name, rows in T.items():
        print(f"{name:16s} {len(rows):4d} rows  {digest(OUT)[name + '.csv']}")
