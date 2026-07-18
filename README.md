# Consumer Complaints Analysis

Analysis of ~62,500 consumer complaints filed with the CFPB (Consumer
Financial Protection Bureau) between 2017–2023, to identify seasonal
patterns, high-complaint products, resolution outcomes, and gaps in
company responsiveness.

## Dataset

| Field | Description |
|---|---|
| Complaint ID | Unique complaint identifier |
| Submitted via | Channel used to file the complaint (Web, Phone, Referral, etc.) |
| Date submitted / Date received | Filing and receipt dates |
| State | Consumer's mailing state |
| Product / Sub-product | Financial product the complaint relates to |
| Issue / Sub-issue | Nature of the complaint |
| Company response to consumer | How the complaint was resolved |
| Timely response? | Whether the company responded within the required window |

~62,500 rows, 12 fields. Full field definitions in
`ConsumerComplaints_DataDictionary.csv`.

## Tools

- **MS Excel** — initial data inspection and cleaning
- **Python (Pandas)** — full analysis (`analysis.py`)
- **PostgreSQL** — equivalent SQL version (`analysis_queries.sql`)

## Key Questions & Findings

### 1. Do consumer complaints show any seasonal pattern?
Using only complete calendar years (2018–2022, to avoid partial-year bias
from 2017 and 2023), complaint volume is **fairly stable year-round with a
mild spring/late-summer bump** — April and August are the highest months,
February the lowest. There's no dramatic seasonal spike; volume varies by
roughly 20% between the slowest and busiest months, suggesting complaint
filing is driven more by ongoing product issues than by seasonal events.

### 2. Which products generate the most complaints, and what are the most common issues?

| Product | Complaints |
|---|---|
| Checking or savings account | 24,814 |
| Credit card or prepaid card | 16,197 |
| Credit reporting / repair services | 7,710 |
| Mortgage | 6,601 |
| Money transfer / virtual currency | 3,453 |
| Debt collection | 2,736 |

**Checking or savings accounts** generate by far the most complaints
(~40% of all complaints). Within that product, the top issues are:
1. Managing an account (15,109)
2. Closing an account (2,953)
3. Opening an account (2,725)
4. Being charged by a lender/company without authorization (2,493)
5. Problems caused by low funds (1,330)

This points to friction in core day-to-day account servicing — not fraud
or one-off events — as the dominant driver of complaints.

### 3. How are complaints typically resolved?

| Resolution | % of Complaints |
|---|---|
| Closed with explanation | 65.65% |
| Closed with monetary relief | 23.51% |
| Closed with non-monetary relief | 8.43% |
| In progress | 2.39% |

Two-thirds of complaints are closed with an explanation only (no
compensation). Roughly **1 in 4 complaints results in monetary relief** to
the consumer, suggesting a meaningful share of complaints are found valid
enough to warrant a payout.

### 4. What can be learned from complaints with untimely responses?

Only ~3.9% of complaints (2,403 of 61,022 with a known status) received an
untimely response — but the pattern within that group is informative:

- **Untimely responses skew toward Debt Collection (6.44%) and Credit
  Reporting (6.32%)** — more than double the rate for Mortgage (0.24%),
  which is likely under stricter regulatory response deadlines.
- **Untimely complaints are more likely to end in monetary relief**
  (28.71% vs. 23.89% for on-time responses) — consistent with companies
  settling complaints they've already mishandled procedurally, rather than
  risk further escalation.
- **Nearly 80% of untimely responses come from web-submitted complaints**,
  simply because the Web is the dominant filing channel overall (73% of
  all complaints) — so this isn't a channel-specific delay, just volume.

**Takeaway:** untimely responses are rare, but they cluster in debt
collection and credit reporting, and they correlate with worse company
handling overall (i.e., paying out more often) — both are good candidates
for a company to prioritize if trying to reduce complaint escalation and
resolution cost.

## Files

- `analysis_queries.sql` — PostgreSQL queries for all four questions
- `analysis.py` — Python/Pandas version of the same analysis
- `data/Consumer_Complaints.xlsx` — source dataset
- `ConsumerComplaints_DataDictionary.csv` — field-level data dictionary

## Author

**G. Assisi Anbarasan** — [LinkedIn](#) · assisianbarasan@gmail.com
