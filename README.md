# International Shipment Tracking

End-to-end logistics analytics project for monitoring international shipments across ocean, air, and road freight. The pipeline covers synthetic data generation, PostgreSQL database modeling and data quality validation, interactive Power BI reporting, and automated delay detection with alert-payload preparation using n8n.

---

## Key Highlights

- **Relational Data Model:** Normalized schema covering `carriers`, `shipments`, `shipment_events`, and `shipment_documents`.
- **Dynamic Data Generation:** Python script (`generate_data.py`) supporting dynamic reference dates via CLI (`argparse`) for reproducible snapshots.
- **SQL Analytics & Data Quality:** Analytical queries for KPIs, carrier reliability, delays, and automated integrity checks.
- **Executive Dashboard (Power BI):** Operational visibility of shipment status, active delay/exception alerts, and carrier On-Time % performance.
- **Automated Monitoring & Resilience (n8n):** Daily scheduled workflow with retry logic, request timeout, structured alert-payload preparation, and explicit failure logging.

---

## Repository Structure

- `automation/`
  - `shipment_delay_alerts.json` — n8n workflow (schedule, filtering, alert-payload preparation & error logging)
  - `n8n_workflow.png` — Updated workflow screenshot
- `Dashboard/`
  - `dashboard.png` — Power BI dashboard screenshot
  - `*.pbix` — Power BI report file (if versioned)
- `Data/`
  - `carriers.csv`
  - `shipments.csv`
  - `shipment_events.csv`
  - `shipment_documents.csv`
- `docs/`
  - `carrier_performance_query.png` — PostgreSQL carrier performance query & output screenshot
  - `powerbi_dashboard.png` — Updated Power BI dashboard screenshot
- `Scripts/`
  - `generate_data.py` — Synthetic dataset generator with dynamic `--ref-date`
- `sql/`
  - `01_create_tables.sql` — Database schema & constraints
  - `02_queries.sql` — Business & operational KPI queries
  - `03_data_quality_checks.sql` — Referential, null, and logic validation checks
- `.gitignore`
- `LICENSE`
- `README.md`

---

## Data Model (PostgreSQL)

The PostgreSQL database (`shipment_tracking`) uses four relational tables connected via `1:N` relationships:

| Table | Role | Key Relationship |
| :--- | :--- | :--- |
| `public.carriers` | Carrier master data & modal | `carrier_id` (1) → (*) `shipments` |
| `public.shipments` | Core shipment records, origin/destination, status, ETAs | `shipment_id` (1) → (*) `shipment_events` / `shipment_documents` |
| `public.shipment_events` | Tracking milestones and event history | Linked via `shipment_id` |
| `public.shipment_documents` | Trade documents and approval status (`doc_status`) | Linked via `shipment_id` |

---

## Validated KPIs (Current Snapshot)

Numbers validated across **SQL**, **Power BI**, and **n8n** with zero discrepancies:

| Metric | Value |
| :--- | ---: |
| **Total Shipments** | 220 |
| **Carriers Monitored** | 10 |
| **Delivered** | 173 |
| **In Transit** | 35 |
| **Delayed** | 7 |
| **Exception** | 5 |
| **Active Alerts (`Delayed` + `Exception`)** | 12 |

### On-Time % by Carrier (Top & Bottom)

- **Top performers:** `AeroFreight Express` (76.92%), `SkyBridge Cargo` (73.68%), `Continental Road Freight` (66.67%)
- **Lowest performer:** `Meridian Container Line` (26.09%)

### SQL Validation (PostgreSQL)

Diagnostic and carrier performance queries were executed directly in PostgreSQL to validate data integrity and compute on-time delivery rates (`On Time %`) per carrier before building the dashboard.

![Carrier performance query results in PostgreSQL](docs/carrier_performance_query.png)

### Power BI Dashboard

The interactive dashboard mirrors the SQL results and highlights the 12 critical active shipments (`Delayed` and `Exception`) with origin country, destination city, status, and planned ETA.

![Power BI Dashboard](docs/powerbi_dashboard.png)

---

## Automation Workflow (n8n)

The `Shipment delay alerts` workflow monitors `Data/shipments.csv` and identifies shipments requiring immediate follow-up. It prepares structured alert data for downstream use; **it does not currently send email notifications or deliver alerts through an external communication channel.**

- **Triggers:**
  - `Daily 08:00 Schedule` (automated daily run at 08:00)
  - `When clicking 'Execute workflow'` (manual trigger for testing)
- **Core Pipeline:**
  1. `HTTP Request` (`GET` from GitHub raw CSV) with **15s timeout**, **3 retries** (**5s** delay), and error output routing.
  2. `Extract from File` (parses 220 CSV rows).
  3. `Filter` (retains rows where `status` is `Delayed` or `Exception` — 12 alerts in the current snapshot).
  4. `Edit Fields` (builds a structured payload with `alert_message`, `shipment_id`, `status`, `eta_planned`, and `checked_at`).
- **Error Handling:**
  - Failed HTTP requests are routed to `Log HTTP Failure`, recording `severity`, `error_message`, `failed_at`, and `source_url` instead of failing silently.

![n8n Workflow](automation/n8n_workflow.png)

---

## How to Reproduce

### 1. Generate Data

Run the generator script using the current date or pass a custom reference date:

- Default (uses today's date): `python Scripts/generate_data.py`
- Custom reference date: `python Scripts/generate_data.py --ref-date 2026-12-31`

### 2. Set Up & Validate the Database (PostgreSQL)

Execute the SQL scripts in order:

1. `sql/01_create_tables.sql`
2. Load generated CSVs from `Data/` into their matching tables
3. `sql/03_data_quality_checks.sql`
4. `sql/02_queries.sql`

### 3. Open the Power BI Dashboard

1. Open the `.pbix` file in `Dashboard/` with **Power BI Desktop**.
2. Update the PostgreSQL credentials if needed (Database authentication, `localhost:5432`) and click **Refresh**.

### 4. Run the n8n Workflow

1. Open n8n (`http://localhost:5678`).
2. Click **`...`** > **Import from File...** and select `automation/shipment_delay_alerts.json`.
3. Click **Execute workflow** to verify the pipeline runs and prepares the alert payloads (or activate the workflow for the daily 08:00 schedule).

---

## Tech Stack

- **Data Generation:** Python (`argparse`, `csv`)
- **Database & Validation:** PostgreSQL / SQL
- **BI & Visualization:** Power BI (DAX)
- **Automation:** n8n
- **Version Control:** Git & GitHub
