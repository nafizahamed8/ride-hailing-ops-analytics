CREATE OR REPLACE VIEW fact_requests AS
SELECT request_id, driver_id, pickup_point, status, request_ts,
       request_date, hour, time_slot, trip_minutes
FROM stg_requests;

DROP TABLE IF EXISTS dim_pickup_point;
CREATE TABLE dim_pickup_point AS SELECT DISTINCT pickup_point FROM stg_requests;

DROP TABLE IF EXISTS dim_status;
CREATE TABLE dim_status AS SELECT DISTINCT status FROM stg_requests;

DROP TABLE IF EXISTS dim_time_slot;
CREATE TABLE dim_time_slot AS
SELECT time_slot,
       CASE time_slot WHEN 'Morning Rush' THEN 1 WHEN 'Daytime' THEN 2
                      WHEN 'Evening Rush' THEN 3 WHEN 'Late Night' THEN 4 END AS sort_order
FROM (SELECT DISTINCT time_slot FROM stg_requests) t;