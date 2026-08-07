# MoneyTrail — Version 1

Desktop software for investigative bank statement analysis. Import statements from any
Indian bank (Excel, CSV or PDF), trace fund flows across accounts and people, spot
anomalies, and build a visual money-trail network.

**Works completely offline.** MoneyTrail never connects to the internet — no web fonts, no
content delivery networks, no update checks, no telemetry. Everything stays on the computer
you run it on. This is verified by an automated test that blocks all outbound network access
and then runs the entire application under that block (`tests\test_offline.py`).

**Created by Deepak Kumar**
For any query or help contact **deep.verma116@yahoo.com**

---

## The user manual

A 29-page illustrated manual ships with the application:

```
MoneyTrail\docs\MoneyTrail_User_Manual.pdf
```

Open it from inside the program with the **Manual** button in the top bar, or from the
`docs` folder. It works offline like everything else, and every screenshot in it is taken
from the running application.

---

## Getting the application

The `.exe` has to be compiled on Windows — it cannot be cross-compiled. There are two ways
to get one, and neither needs any programming.

### Option A — build it on your PC (one double-click)

Install **Python 3.10 or newer** once from [python.org](https://www.python.org/downloads/),
ticking **"Add python.exe to PATH"** during setup. Then double-click:

```
build\build.bat
```

It sets everything up and produces:

```
dist\MoneyTrail\MoneyTrail.exe
```

Copy that whole `MoneyTrail` folder to as many desktops as you like — a network share, a USB
stick, wherever. Run the `.exe`. No installer, no admin rights, nothing to configure.

### Option B — let GitHub build it (no Python on your PC at all)

1. Create a free GitHub account and a new **private** repository.
2. Upload this folder to it.
3. Open the **Actions** tab → **Build Windows EXE** → **Run workflow**.
4. When it finishes (about five minutes), download the **MoneyTrail-Windows** artifact and
   unzip it.

That produces exactly the same application, built on a clean Windows machine. The workflow
is already written for you in `.github/workflows/build-windows-exe.yml`.

### Option C — run it now without building

```
Windows :  run.bat
macOS    :  ./run.sh
Linux    :  ./run.sh
```

Same application, same data, no build step. Useful for trying it before you package it.

---

## Signing in

| User ID | Password |
|---|---|
| `deepak1909` | `EDHIU@121` |

Passwords are salted and PBKDF2-hashed (200,000 iterations) — never stored in plain text.
Add more users or change any password from the **Users** screen.

---

## Where your data lives

A folder is created next to the application:

```
MoneyTrail\
├── MoneyTrail.exe
└── MoneyTrailData\
    ├── moneytrail.db      SQLite — cases, accounts, transactions, findings, merge log
    ├── statements\        a copy of every statement you imported
    ├── exports\           Excel workbooks, HTML reports, network images
    ├── cases\             per-case working folder
    └── logs\
```

Back up `MoneyTrailData` and you have backed up everything. Copy it to another desktop
alongside the app and every case moves with it. The **Data folder** button opens it.

---

## Choosing files

Two ways, everywhere a file is needed:

- **📂 Choose file(s) from my computer** — opens the normal Windows file dialog.
- The built-in folder browser underneath, which works even if the system dialog is
  unavailable (locked-down machines, remote desktop sessions).

**Bulk upload** queues as many statements as you like — browse to a folder and press
**+ All** to take everything in it — then choose:

- **All into this case** — every account lands together, so the trail links them into one
  network.
- **One case per file** — each file becomes its own case with its own analysis.

Files that fail are reported individually; the rest still import.

---

## Statement formats

Twelve real formats from eight banks are covered by the test suite and all parse without
configuration:

| Bank / export | Format | Notes |
|---|---|---|
| Axis (SFIO export) | .xlsx | Multiple accounts in one sheet, split automatically |
| Axis statement | .csv | Title block above the header |
| ICICI (several) | .xlsx | ISO and DD-MM dates in different exports of the same data |
| ICICI pivot workbook | .xlsx | Finds the transaction sheet among Pivot/Working sheets |
| HDFC | .xls | 23 rows of address block, then a `****` ruler row |
| Kotak CASA | .xlsx | Header at row 13, timestamps inside the date column |
| DCB | .pdf | Header only on page 1; later pages inherit it |
| IOB ledger | .csv | Seven single-column preamble lines before the header |
| Federal / SBI | .xlsx, .csv | Standard layouts |

The parser makes no assumption beyond *"somewhere in this file is a table with a date, a
narration and an amount"*. It scores each row to find the real header, joins headers split
across two lines, reads a single signed amount column or separate Dr/Cr columns or a Dr/Cr
flag, and pulls the account number and holder from the free-text block above the table —
or from the filename — when there is no column for them.

### Dates

Statements use DD/MM/YYYY, MM/DD/YYYY, YYYY-MM-DD, `11-OCT-2004`, `03/02/24`,
`01-04-2023 11:25:01` and raw Excel serial numbers. Guessing per row is dangerous: the same
value can be read two ways and a transaction silently moves by up to eleven months.

So the format is inferred **once per column, from the whole column**, on evidence:

- any day component above 12 proves the column is day-first;
- any month component above 12 proves it is month-first;
- a column with neither is genuinely ambiguous, and Indian statements are overwhelmingly
  day-first, so that is the documented default.

**Everything is then displayed as DD/MM/YYYY**, throughout the interface and every export,
whatever the source used. The import dialog tells you which format was detected.

### Months

Months are always shown by name — **March 2024**, never `2024-03` — in the period filter,
the filter chips, the charts and the tables.

---

## Entity name cleaning

The same counterparty is written many ways across banks and channels:

```
FAIR VAKKAYIL JOHN · FAIRVAKK · FAIR V JOHN · FAIRVJOH · Mr FAIR VAKKAYIL JOHN
LEARNING EMPOWERING APPLICATION & DEVELOPMENT LLP · LEARNING EMPOWERI ·
LEARNING EMPOWERING GPMN ICICI BANK LIMITED
```

Names are cleaned (honorifics, legal suffixes, bank names, payment-app boilerplate,
reference numbers and UPI handles removed), then matched by exact key, prefix containment
(which catches truncation), abbreviated forms, long shared prefixes, distinctive word
overlap, and a bounded edit distance.

Three deliberate safeguards, because **wrongly merging two people is far worse than leaving
one party split in two**:

- A one-letter *substitution* at equal length is never merged — `RAJESH KUMAR` and
  `RAMESH KUMAR` stay separate. Only insertions and deletions merge, which is how
  transliteration variants behave (`SYED` / `SAYED`).
- Two-word names are never abbreviated to initial + surname, or `ROBERT MATHEW` and
  `ROBIN MATHEW` would both become `RMATHEW`.
- Generic words are not evidence. `EAST END SERVICE STATION` and `BOWRING SERVICE STATION`
  share two long words and are still two different filling stations. Place names are
  treated the same way.
- Account identifiers (`A/C 34020100013521 (BANK OF BARODA)`) are never fuzzy matched at
  all — they would otherwise reduce to the same key once digits and bank words are stripped.

Matching runs **across the whole case**, not per file. A counterparty appearing in two
different accounts — exactly the link a money trail exists to show — is one node.

Every merge is recorded, so you can audit exactly what was joined to what.

On the twelve sample statements: **27,116 transactions, 97.1% of counterparties identified.**

---

## Searching and filtering

One filter bar sits on both the **Transactions** screen and the **money trail**. Any filter
you set reshapes *everything* together — the figures, the findings, the network graph, the
charts, the trail chains and the exports.

| Filter | What it does |
|---|---|
| **Search** | Free text across narration, party, reference and transaction ID |
| **Party** | Case-insensitive search, or tick specific parties (each shows count and value) |
| **Type** | Clubbed transaction types, grouped — see below |
| **Period** | Financial years (1 Apr – 31 Mar), months by name, or an exact DD/MM/YYYY range |
| **Amount** | Minimum, maximum, or one-click thresholds |
| **In / Out** | Credits only, debits only, or both |

Filters combine and each shows as a removable chip. Press <kbd>/</kbd> to jump to search.
Clicking any counterparty in the network graph filters everything to that party.

### Transaction types

Similar transactions are clubbed into readable, direction-aware types rather than raw bank
codes — a UPI debit is a *UPI Payment*, a UPI credit a *UPI Receipt*. Those roll up into
eight groups you can filter wholesale:

| Group | Types |
|---|---|
| **Cash** | Cash Withdrawal, Cash Deposit, and reversals |
| **Digital transfer** | UPI Payment/Receipt, IMPS In/Out, NEFT–RTGS In/Out, Internal Transfer |
| **Card** | Card/POS Purchase, Card Refund, Credit Card Payment |
| **Income** | Salary Credit, Interest Credit |
| **Obligations** | Loan/EMI, ECS/NACH, Tax Payment |
| **Cheque** | Cheque Paid, Cheque Deposited |
| **Charges** | Bank Charges & GST, and reversals |
| **Other** | Anything unclassified |

### Building a network from a selection

- **Build network** uses every transaction matching the current filters.
- Tick rows and **Network from N selected** uses exactly those.

Either way a banner marks the view as filtered, so no figure is mistaken for the full
picture.

---

## What the analysis does

**Money-trail network.** Case accounts are blue squares, counterparties are circles sized by
value. A dashed violet edge means money moved directly between two accounts inside the case
— the person-to-person trail. Filter by role, set a minimum value, drag nodes, click to
filter.

**Trail chains.** Money in, then straight back out within three days: source → the account
it rested in → every destination it fanned out to. The clearest single view of layering.

**Anomaly suite**, recomputed from scratch on every filtered view:

| Test | What it looks for |
|---|---|
| Concentration | Share of value through the top 10 counterparties; Herfindahl index |
| Self-transfer | Volume moved between the subject's own accounts across banks |
| Pass-through | Credits ≥ ₹50,000 dispersed ≥80% within 3 days |
| Round sums | Transactions ≥ ₹50,000 that are exact multiples of ₹10,000 |
| Repeat amounts | Same party + same amount, 3+ times, ≥ ₹10,000 |
| Benford's law | χ² on the leading-digit distribution |
| Balance continuity | Rows where running balance ≠ prior balance ± amount |
| Cash intensity | Withdrawal/deposit totals; amounts in the ₹45k–₹50k band |
| Outliers | Q3 + 3×IQR and a strict Q3 + 10×IQR fence, plus z-scores |
| Velocity | Monthly turnover z-score ≥ 2 |
| Weekend | Share and value of Saturday/Sunday activity |

> **On Benford's law.** Retail spending, UPI micro-payments and fixed EMIs break it
> naturally. A high χ² on a personal account is **not** evidence of fabricated data. Treat
> it as a prompt to re-test the large-value subset, not as a finding.

---

## Downloads

The **Download** menu on the money trail, and **Download Excel** on the Transactions screen.
Every one respects the filters currently applied:

- **Excel workbook (.xlsx)** — summary, findings, full ledger with type/group/financial-year
  columns, transaction types, counterparties, channel mix, monthly flows, one tab per
  anomaly test, network nodes and links, trail chains.
- **Interactive report (.html)** — one self-contained file with the network graph, charts
  and evidence tables. Opens in any browser with nothing beside it.
- **Network image (.png)** — the graph as laid out on screen, at 2× resolution.
- **Network vector (.svg)** — the same graph as vector art, for print.

Everything saves to `MoneyTrailData\exports` **and** downloads through the browser.

---

## Keyboard shortcuts

| Key | Action |
|---|---|
| <kbd>/</kbd> | Focus the filter search |
| <kbd>Alt</kbd>+<kbd>H</kbd> | Home |
| <kbd>Alt</kbd>+<kbd>T</kbd> | Transactions |
| <kbd>Alt</kbd>+<kbd>M</kbd> | Money trail |
| <kbd>Esc</kbd> | Close the open panel |

---

## Testing

```
python tests\test_e2e.py       full application through its API, with verified figures
python tests\test_formats.py   every supported statement layout and date format
python tests\test_offline.py   the whole workflow with all network access blocked
python tests\multi_bank.py     imports all sample statements into one network
```

`test_offline.py` does not merely avoid the network — it forbids it. Every outbound socket
to anything but the loopback interface raises an error, so if any part of the application
tried to reach the internet the test would fail rather than quietly pass because the machine
happened to be online.

`test_e2e.py` asserts headline figures against values independently recomputed from the
source — totals, round sums, cash, balance breaks, Benford χ², largest transaction — plus
authentication, CSRF rejection, filters, scoped analysis, exports, bulk upload, user
management and persistence across restart.

---

## Troubleshooting

**Does MoneyTrail need internet?** No. Once you have the application folder, it never
touches the network. The only exception is the *first* run of Option A or C, which downloads
the software libraries once; a finished `.exe` needs nothing at any point.

**"Native window unavailable", opens in a browser instead.** Only the window wrapper is
missing; the application is working. Install the Edge WebView2 runtime (free from Microsoft)
or `pip install pywebview`.

**Antivirus flags the .exe.** PyInstaller executables are self-extracting and are frequently
false-positived. The build comes from source you have in front of you; add an exclusion if
policy allows.

**"Choose file from my computer" does nothing.** The system dialog is unavailable on that
machine. Use the folder browser directly beneath the button.

**Import says a column is missing.** The dialog lists the headers it found. Pick a different
sheet, or check the file really has a date column, a narration column and an amount.

**PDF import fails.** Install `pdfplumber`. If the PDF is a scan rather than text, OCR it
first — there is no OCR built in.

**A date looks wrong.** The import dialog reports the format detected for that file. If a
column is genuinely ambiguous it is read day-first; re-import with a corrected file if the
bank used US ordering with no day above 12 anywhere in the column.

---

## A caveat that matters

Every finding is an **analytical lead requiring independent verification**, not a conclusion
of wrongdoing. Counterparty names come from bank narration text, which is truncated and
inconsistent, so some merges will be imperfect — the merge log exists so you can check them.
Always trace a flagged transaction back to the underlying record before acting on it.

---

MoneyTrail Version 1 · Created by Deepak Kumar · deep.verma116@yahoo.com
