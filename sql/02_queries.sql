-- International Shipment Tracking - KPI Queries (PostgreSQL)
-- Uses CURRENT_DATE dynamically (no hardcoded reference date).

-- 1) Dashboard: shipments by status (count + % share)
SELECT
    status,
    COUNT(*) AS total,
    ROUND(100.0 * COUNT(*) / NULLIF(SUM(COUNT(*)) OVER (), 0), 1) AS share_pct
FROM shipments
GROUP BY status
ORDER BY total DESC;

-- 2) Carrier performance: on-time %, average actual transit days and freight cost
--    Scope: Delivered shipments only (guaranteed non-null eta_actual via CHECK constraint)
SELECT
    c.carrier_name,
    c.modal,
    COUNT(*) AS delivered,
    SUM(CASE WHEN s.eta_actual <= s.eta_planned THEN 1 ELSE 0 END) AS on_time_count,
    ROUND(
        100.0 * SUM(CASE WHEN s.eta_actual <= s.eta_planned THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0),
        1
    ) AS on_time_pct,
    ROUND(AVG(s.eta_actual - s.etd_actual), 1) AS avg_transit_days,
    ROUND(AVG(s.freight_cost_usd), 2) AS avg_freight_usd
FROM shipments s
JOIN carriers c ON c.carrier_id = s.carrier_id
WHERE s.status = 'Delivered'
GROUP BY c.carrier_name, c.modal
ORDER BY on_time_pct DESC, delivered DESC;

-- 3) Late shipments and exceptions
--    GREATEST(0, ...) prevents negative days_late for early Exceptions not yet past ETA
SELECT
    shipment_id,
    origin_city,
    destination_city,
    status,
    eta_planned,
    GREATEST(0, CURRENT_DATE - eta_planned) AS days_late
FROM shipments
WHERE status IN ('Delayed', 'Exception')
ORDER BY days_late DESC, eta_planned ASC;

-- 4) Pending documents on active shipments (detail per shipment)
SELECT
    s.shipment_id,
    s.status,
    COUNT(*) AS pending_docs
FROM shipments s
JOIN shipment_documents d ON d.shipment_id = s.shipment_id
WHERE d.doc_status = 'Pending'
  AND s.status <> 'Delivered'
GROUP BY s.shipment_id, s.status
ORDER BY pending_docs DESC, s.shipment_id ASC;

-- 5) Pending documents summary KPI (% of active shipments with >= 1 pending document)
WITH active_shipments AS (
    SELECT shipment_id
    FROM shipments
    WHERE status <> 'Delivered'
),
shipments_with_pending AS (
    SELECT DISTINCT d.shipment_id
    FROM shipment_documents d
    JOIN active_shipments a ON a.shipment_id = d.shipment_id
    WHERE d.doc_status = 'Pending'
)
SELECT
    (SELECT COUNT(*) FROM active_shipments) AS total_active_shipments,
    (SELECT COUNT(*) FROM shipments_with_pending) AS active_with_pending_docs,
    ROUND(
        100.0 * (SELECT COUNT(*) FROM shipments_with_pending)
        / NULLIF((SELECT COUNT(*) FROM active_shipments), 0),
        1
    ) AS pct_active_with_pending_docs;
