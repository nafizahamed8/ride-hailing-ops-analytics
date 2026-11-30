-- Query 1: overall KPIs
SELECT
  COUNT(*) AS total_requests,
  COUNT(*) FILTER (WHERE status = 'Trip Completed') AS completed,
  COUNT(*) FILTER (WHERE status = 'Cancelled') AS cancelled,
  COUNT(*) FILTER (WHERE status = 'No Cars Available') AS no_cars,
  ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'Trip Completed') / COUNT(*), 1) AS completion_rate_pct
FROM stg_requests;

-- Query 2: the 8 hours with the most unmet demand
SELECT hour,
       COUNT(*) AS requests,
       COUNT(*) FILTER (WHERE status <> 'Trip Completed') AS unmet,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status <> 'Trip Completed') / COUNT(*), 1) AS unmet_pct
FROM stg_requests
GROUP BY hour
ORDER BY unmet DESC, hour
LIMIT 8;

-- Query 3: the 3 worst hours for unmet demand at each pickup point
WITH hourly AS (
  SELECT pickup_point, hour,
         COUNT(*) AS requests,
         COUNT(*) FILTER (WHERE status <> 'Trip Completed') AS unmet
  FROM stg_requests
  GROUP BY pickup_point, hour
),
ranked AS (
  SELECT pickup_point, hour, requests, unmet,
         ROUND(100.0 * unmet / requests, 1) AS unmet_pct,
         RANK() OVER (PARTITION BY pickup_point ORDER BY unmet DESC) AS unmet_rank
  FROM hourly
)
SELECT * FROM ranked
WHERE unmet_rank <= 3
ORDER BY pickup_point, unmet_rank;

-- Query 4: daily requests and cancellation rate, with the change from the previous day
WITH daily AS (
  SELECT request_date,
         COUNT(*) AS requests,
         COUNT(*) FILTER (WHERE status = 'Cancelled') AS cancelled
  FROM stg_requests
  GROUP BY request_date
)
SELECT request_date, requests, cancelled,
       ROUND(100.0 * cancelled / requests, 1) AS cancel_rate_pct,
       requests - LAG(requests) OVER (ORDER BY request_date) AS dod_change
FROM daily
ORDER BY request_date;

-- Query 5a: drivers with the highest cancellation rate (at least 10 assigned requests)
SELECT driver_id,
       COUNT(*) AS assigned_requests,
       COUNT(*) FILTER (WHERE status = 'Cancelled') AS cancelled,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'Cancelled') / COUNT(*), 1) AS cancel_rate_pct
FROM stg_requests
WHERE driver_id IS NOT NULL
GROUP BY driver_id
HAVING COUNT(*) >= 10
ORDER BY cancel_rate_pct DESC, driver_id
LIMIT 20;

-- Query 5b: how concentrated are cancellations? Drivers split into 10 equal groups (deciles)
WITH per_driver AS (
  SELECT driver_id,
         COUNT(*) FILTER (WHERE status = 'Cancelled') AS cancelled
  FROM stg_requests
  WHERE driver_id IS NOT NULL
  GROUP BY driver_id
),
ranked AS (
  SELECT driver_id, cancelled,
         NTILE(10) OVER (ORDER BY cancelled DESC) AS decile
  FROM per_driver
)
SELECT decile,
       COUNT(*) AS drivers,
       SUM(cancelled) AS cancellations,
       ROUND(100.0 * SUM(cancelled) / SUM(SUM(cancelled)) OVER (), 1) AS share_pct
FROM ranked
GROUP BY decile
ORDER BY decile;