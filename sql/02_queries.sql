-- International Shipment Tracking - KPI queries
-- Reference date of the synthetic dataset: 2026-12-11

-- 1) Dashboard: shipments by status
SELECT status, COUNT(*) AS total
FROM shipments
GROUP BY status
ORDER BY total DESC;

-- 2) Carrier performance: on-time %, average transit time and freight cost
SELECT c.carrier_name, c.modal,
       COUNT(*) AS delivered,
       ROUND(100.0 * SUM(CASE WHEN s.eta_actual <= s.eta_planned THEN 1 ELSE 0 END) / COUNT(*), 1) AS on_time_pct,
       ROUND(AVG(s.eta_actual - s.etd_actual), 1) AS avg_transit_days,
       ROUND(AVG(s.freight_cost_usd), 2) AS avg_freight_usd
FROM shipments s
JOIN carriers c USING (carrier_id)
WHERE s.status = 'Delivered'
GROUP BY c.carrier_name, c.modal
ORDER BY on_time_pct DESC;

-- 3) Late shipments and exceptions
SELECT shipment_id, origin_city, destination_city, status, eta_planned,
       DATE '2026-12-11' - eta_planned AS days_late
FROM shipments
WHERE status IN ('Delayed', 'Exception')
ORDER BY days_late DESC;

-- 4) Pending documents on active shipments
SELECT s.shipment_id, s.status, COUNT(*) AS pending_docs
FROM shipments s
JOIN shipment_documents d USING (shipment_id)
WHERE d.doc_status = 'Pending' AND s.status <> 'Delivered'
GROUP BY s.shipment_id, s.status
ORDER BY pending_docs DESC;
