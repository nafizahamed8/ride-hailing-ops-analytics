# Ride-Hailing Operations Dashboard (Python + PostgreSQL + Power BI)

An end-to-end analytics pipeline and executive Power BI dashboard diagnosing supply–demand bottlenecks across **6,745 ride requests** (July 11–15, 2016). Every Power BI DAX metric is backed by a PostgreSQL star schema and reconciled against SQL validation benchmarks.

**Tech Stack:** Python (`pandas`) · PostgreSQL · SQL · Power BI (Star Schema & DAX)

---

## Dashboard Previews

> Want a full-resolution copy without opening Power BI Desktop? View the **[2-Page Exported PDF Report](power%20bi/ride_hailing_ops.pdf)** or download the interactive **[Power BI Workbook (`.pbix`)](power%20bi/ride_hailing_ops.pbix)**.

### Page 1: Executive Summary
*Tracks headline KPIs, hourly supply–demand balance, and an Unmet Demand % heatmap across time slots and pickup zones.*

![Executive Summary Dashboard](power%20bi/Executive%20Summary.png)

### Page 2: Daily Trends & Root Cause
*Proves daily demand stability (Day-over-Day %) and separates failure modes into driver cancellations vs. vehicle shortages by pickup point.*

![Daily Trends and Root Cause Dashboard](power%20bi/Daily%20Trend%20and%20Root%20Cause.png)

---

## Key Metrics & Operational Findings

| Metric | Value | Notes |
| :--- | :---: | :--- |
| **Total Requests** | **6,745** | Steady volume across 5 weekdays (1,307–1,381/day) |
| **Completed Trips** | **2,831** | **42.0%** Completion Rate |
| **Unmet Demand** | **3,914** | **58.0%** overall failure rate |
| **No Cars Available** | **2,650** | **39.3%** of all requests (1,713 Airport · 937 City) |
| **Cancelled Trips** | **1,264** | **18.7%** of all requests (1,066 City · 198 Airport) |
| **Avg Trip Duration** | **52.41 min** | Across completed trips |

### Unmet Demand % by Time Slot & Pickup Point

| Time Slot | Airport | City | Overall |
| :--- | :---: | :---: | :---: |
| **Morning Rush** | 10.3% | **71.9%** | 59.4% |
| **Daytime** | 31.6% | 47.1% | 41.0% |
| **Evening Rush** | **79.3%** | 24.2% | 66.5% |
| **Late Night** | 54.1% | 58.3% | 56.2% |
| **Total** | **59.0%** | **57.1%** | **58.0%** |

### Core Takeaways
1. **The problem is structural, not a one-day anomaly:** Daily demand stays flat between 1,307 and 1,381 requests per day, confirming a recurring daily supply–demand mismatch.
2. **Airport fails from vehicle shortages in the evening:** Evening Rush hits **79.3% unmet demand** at the Airport, driven overwhelmingly by *No Cars Available* (1,713 Airport vs. 937 City).
3. **City fails from driver cancellations in the morning:** Morning Rush hits **71.9% unmet demand** in the City, driven primarily by *Cancelled Trips* (1,066 City vs. 198 Airport)—likely because drivers avoid long airport runs when morning return demand from the Airport is low (only 10.3% unmet).

---

## End-to-End Workflow

1. **Data Cleaning & Feature Engineering (Python):**
   - `clean.py` standardizes mixed timestamp formats in the raw dataset (`Uber%20Request%20Data.csv`), calculates trip durations (`trip_minutes`), extracts `request_date` and `hour`, maps time slots from `time_slots.json`, and exports a clean staging file (`stg_requests.csv`).
   - `check_driver_concentration.py` evaluates driver-level activity and concentration patterns.
2. **Data Warehousing & SQL Modeling (PostgreSQL):**
   - `load_to_postgres.py` loads `stg_requests.csv` into PostgreSQL.
   - `sql/model.sql` builds a normalized **Star Schema** consisting of `fact_requests` linked to four dimension tables (`dim_date`, `dim_pickup_point`, `dim_status`, and `dim_time_slot` with custom `sort_order`).
   - `sql/analysis.sql` computes baseline KPIs, hourly/daily breakdowns, and root-cause aggregations (logged in `sql/results.txt`) used as ground-truth benchmarks.
3. **Semantic Layer & Visualization (Power BI):**
   - Connected Power BI Desktop to the PostgreSQL star schema and authored **12 DAX measures** (`Total Requests`, `Completed Trips`, `Cancelled Trips`, `No Cars Available`, `Unmet Demand`, `Completion Rate`, `Cancellation Rate`, `No Cars Rate`, `Unmet Demand %`, `Prior Day Requests`, `Day over Day %`, and `Avg Trip Minutes`).
   - Reconciled all DAX outputs against `sql/results.txt` before designing the two-page interactive report (`power bi/ride_hailing_ops.pbix`).

---

## Operational Recommendations

- **Evening Airport Supply Incentives:** Introduce targeted surge multipliers, airport staging bonuses, or pre-shift driver dispatch nudges ahead of the 17:00–21:00 Airport arrival wave to close the 79.3% Evening Rush gap.
- **Morning City Cancellation Controls:** Pair Airport-bound morning trips with guaranteed return-queue priority or deadhead compensation to reduce driver cancellations during the 05:00–09:00 City Morning Rush (71.9% unmet).
- **Dynamic Fleet Rebalancing:** Use hourly unmet-demand alerts by zone to trigger proactive driver repositioning 30–60 minutes before rush-hour inflection points.

---

## Repository Structure

```text
.
├── power bi/
│   ├── ride_hailing_ops.pbix          # Interactive Power BI report
│   ├── ride_hailing_ops.pdf           # Exported 2-page PDF dashboard
│   ├── Executive Summary.png          # Page 1 preview
│   └── Daily Trend and Root Cause.png # Page 2 preview
├── sql/
│   ├── model.sql                      # Star schema DDL (fact + 4 dimensions)
│   ├── analysis.sql                   # SQL KPI & root-cause validation queries
│   └── results.txt                    # Verified SQL benchmark outputs
├── docs/                              # Supporting project documentation
├── clean.py                           # Raw CSV cleaning & time-slot engineering
├── load_to_postgres.py                # PostgreSQL staging loader
├── check_driver_concentration.py      # Driver distribution analysis script
├── test.py                            # Data & pipeline verification script
├── time_slots.json                    # Time-slot boundary definitions
├── stg_requests.csv                   # Cleaned staging dataset
├── Uber%20Request%20Data.csv          # Raw source dataset
├── .gitignore
├── LICENSE
└── README.md
```

---

## How to Reproduce

1. **Clean the raw dataset:** Run `python clean.py` to generate `stg_requests.csv`.
2. **Load into PostgreSQL:** Configure your local PostgreSQL connection and run `python load_to_postgres.py`.
3. **Build the Star Schema & Verify KPIs:** Execute `sql/model.sql` followed by `sql/analysis.sql` in PostgreSQL.
4. **Explore the Dashboard:** Open `power bi/ride_hailing_ops.pbix` in Power BI Desktop (or view `power bi/ride_hailing_ops.pdf` directly).