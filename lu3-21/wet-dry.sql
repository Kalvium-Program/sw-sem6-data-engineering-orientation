-- PostgreSQL. Synthetic fixture, one row for every report date in [1 Mar, 11 Mar).
WITH daily (report_date, rides, trip_complete, precip_mm, trace, weather_ok) AS (
    VALUES
        (DATE '2026-03-01', 120, true,  2.4, false, true),
        (DATE '2026-03-02',  80, true,  0.0, false, true),
        (DATE '2026-03-03',  50, true,  0.0, true,  true),
        (DATE '2026-03-04',  60, true,  0.6, false, true),
        (DATE '2026-03-05',  40, false, 1.2, false, true),
        (DATE '2026-03-06',  75, true,  NULL, false, false),
        (DATE '2026-03-07',   0, true,  1.0, false, true),
        (DATE '2026-03-08', 100, true,  0.0, false, true),
        (DATE '2026-03-09',  90, true,  3.0, false, true),
        (DATE '2026-03-10',  30, true, -0.1, false, false)
), classified AS (
    SELECT report_date, rides, trip_complete,
           CASE
               WHEN weather_ok IS NOT TRUE OR precip_mm IS NULL
                    OR precip_mm < 0 OR trace IS NULL
                    OR (trace AND precip_mm <> 0) THEN 'unknown'
               WHEN trace THEN 'trace'
               WHEN precip_mm >= 1 THEN 'wet'
               WHEN precip_mm = 0 THEN 'dry'
               ELSE 'light'
           END AS weather_group
    FROM daily
), groups (weather_group) AS (
    VALUES ('wet'), ('dry')
)
SELECT g.weather_group,
       COUNT(c.report_date) AS eligible_days,
       SUM(c.rides) AS total_rides,
       ROUND(AVG(c.rides), 2) AS rides_per_day
FROM groups AS g
LEFT JOIN classified AS c
  ON c.weather_group = g.weather_group AND c.trip_complete IS TRUE
GROUP BY g.weather_group
ORDER BY g.weather_group DESC;
