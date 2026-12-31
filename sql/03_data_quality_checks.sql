-- International Shipment Tracking - Data Quality & Cross-Table Consistency Checks
-- Expected result: every check below returns issue_count = 0.

SELECT '01_orphan_shipments_carrier' AS check_name, COUNT(*) AS issue_count
FROM shipments s
LEFT JOIN carriers c ON c.carrier_id = s.carrier_id
WHERE c.carrier_id IS NULL

UNION ALL
SELECT '02_modal_mismatch_carrier_vs_shipment', COUNT(*)
FROM shipments s
JOIN carriers c ON c.carrier_id = s.carrier_id
WHERE s.modal <> c.modal

UNION ALL
SELECT '03_orphan_events_shipment', COUNT(*)
FROM shipment_events e
LEFT JOIN shipments s ON s.shipment_id = e.shipment_id
WHERE s.shipment_id IS NULL

UNION ALL
SELECT '04_orphan_documents_shipment', COUNT(*)
FROM shipment_documents d
LEFT JOIN shipments s ON s.shipment_id = d.shipment_id
WHERE s.shipment_id IS NULL

UNION ALL
SELECT '05_shipments_without_events', COUNT(*)
FROM shipments s
LEFT JOIN shipment_events e ON e.shipment_id = s.shipment_id
WHERE e.event_id IS NULL

UNION ALL
SELECT '06_shipments_without_documents', COUNT(*)
FROM shipments s
LEFT JOIN shipment_documents d ON d.shipment_id = s.shipment_id
WHERE d.document_id IS NULL

UNION ALL
SELECT '07_delivered_missing_eta_actual', COUNT(*)
FROM shipments
WHERE status = 'Delivered' AND eta_actual IS NULL

UNION ALL
SELECT '08_active_with_eta_actual', COUNT(*)
FROM shipments
WHERE status <> 'Delivered' AND eta_actual IS NOT NULL

UNION ALL
SELECT '09_transport_doc_modal_mismatch', COUNT(*)
FROM shipments s
JOIN shipment_documents d ON d.shipment_id = s.shipment_id
WHERE (s.modal = 'Sea'  AND d.document_type IN ('Air Waybill', 'CMR'))
   OR (s.modal = 'Air'  AND d.document_type IN ('Bill of Lading', 'CMR'))
   OR (s.modal = 'Road' AND d.document_type IN ('Bill of Lading', 'Air Waybill'))

UNION ALL
SELECT '10_duplicate_shipment_ids', COUNT(*)
FROM (
    SELECT shipment_id FROM shipments GROUP BY shipment_id HAVING COUNT(*) > 1
) dup;
