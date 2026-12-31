# International Shipment Tracking

End-to-end logistics analytics and automated alerting project for monitoring international shipments across ocean, air, and road freight. The pipeline covers synthetic data generation, PostgreSQL database modeling and data quality validation, interactive Power BI reporting, and automated delay alerting with n8n.

---

## Key Highlights

* **Relational Data Model:** Normalized schema covering `carriers`, `shipments`, `shipment_events`, and `shipment_documents`.
* **Dynamic Data Generation:** Python script (`generate_data.py`) supporting dynamic reference dates via CLI (`argparse`) for reproducible snapshots.
* **SQL Analytics & Data Quality:** Analytical queries for KPIs, carrier reliability, delays, and automated integrity checks.
* **Executive Dashboard (Power BI):** Operational visibility of shipment status, active delay/exception alerts, and carrier On-Time % performance.
* **Automated Alerting & Resilience (n8n):** Daily scheduled workflow with retry logic, request timeout, and explicit failure logging.

---

## Repository Structure

```text
international-shipment-tracking/
├── automation/
│   ├── shipment_delay_alerts.json   # n8n workflow (schedule, filter, alerts & error logging)
│   └── n8n_workflow.png             # Updated workflow screenshot
├── Dashboard/
│   ├── dashboard.png                # Power BI dashboard screenshot
│   └── *.pbix                       # Power BI report file (if versioned)
├── Data/
│   ├── carriers.csv
│   ├── shipments.csv
│   ├── shipment_events.csv
│   └── shipment_documents.csv
├── scripts/
│   └── generate_data.py             # Synthetic dataset generator with dynamic --ref-date
├── sql/
│   ├── 01_create_tables.sql         # Database schema & constraints
│   ├── 02_queries.sql               # Business & operational KPI queries
│   └── 03_data_quality_checks.sql   # Referential, null, and logic validation checks
└── README.md
```

---

## Validated KPIs (Current Snapshot)

Numbers validated across **SQL**, **Power BI**, and **n8n**:

| Metric | Value |
| :--- | ---: |
| **Total Shipments** | 220 |
| **Delivered** | 173 |
| **In Transit** | 35 |
| **Delayed** | 7 |
| **Exception** | 5 |
| **Active Alerts (`Delayed` + `Exception`)** | 12 |

### On-Time % by Carrier (Top & Bottom)

* **Top performers:** `AeroFreight Express` (76.92%), `SkyBridge Cargo` (73.68%), `Continental Road Freight` (66.67%)
* **Lowest performer:** `Meridian Container Line` (26.09%)

![Power BI Dashboard](Dashboard/dashboard.png)

---

## Automation Workflow (n8n)

The `Shipment delay alerts` workflow monitors `Data/shipments.csv` and flags shipments requiring immediate follow-up.

* **Triggers:**
  * `Daily 08:00 Schedule` (automated daily run at 08:00)
  * `When clicking 'Execute workflow'` (manual trigger for testing)
* **Core Pipeline:**
  1. `HTTP Request` (`GET` from GitHub raw CSV) with **15s timeout**, **3 retries** (`5s` delay), and error output routing.
  2. `Extract from File` (parses 220 CSV rows).
  3. `Filter` (retains rows where `status` is `Delayed` or `Exception` — 12 alerts in the current snapshot).
  4. `Edit Fields` (builds a structured payload with `alert_message`, `shipment_id`, `status`, `eta_planned`, and `checked_at`).
* **Error Handling:**
  * Failed HTTP requests are routed to `Log HTTP Failure`, recording `severity`, `error_message`, `failed_at`, and `source_url` instead of failing silently.

![n8n Workflow](automation/n8n_workflow.png)

---

## How to Reproduce

### 1. Generate Data

Run the generator script using the current date or pass a custom reference date:

```bash
# Default (uses today's date)
python scripts/generate_data.py

# Custom reference date
python scripts/generate_data.py --ref-date 2026-12-31
```

### 2. Set Up & Validate the Database (PostgreSQL)

Execute the SQL scripts in order:

```sql
1. sql/01_create_tables.sql
2. -- Load generated CSVs from Data/ into their matching tables
3. sql/03_data_quality_checks.sql
4. sql/02_queries.sql
```

### 3. Run the n8n Workflow

1. Open n8n (`http://localhost:5678`).
2. Click **`...`** > **Import from File...** and select `automation/shipment_delay_alerts.json`.
3. Click **Execute workflow** to verify the pipeline runs end-to-end (or activate the workflow for the daily 08:00 schedule).

---

## Tech Stack

* **Data Generation:** Python (`argparse`, `csv`)
* **Database & Validation:** PostgreSQL / SQL
* **BI & Visualization:** Power BI (DAX)
* **Automation:** n8n
* **Version Control:** Git & GitHub