SELECT 'dbo.ACCIDENT_VERIFY' AS table_name, COUNT(*) AS current_rows, 43 AS sample_rows, COUNT(CASE WHEN verify_id BETWEEN 'VER5001' AND 'VER6026' THEN 1 END) AS conflicts FROM dbo.ACCIDENT_VERIFY;
SELECT 'dbo.ACCIDENT_REPORT' AS table_name, COUNT(*) AS current_rows, 46 AS sample_rows, COUNT(CASE WHEN report_id BETWEEN 'RPT5001' AND 'RPT6041' THEN 1 END) AS conflicts FROM dbo.ACCIDENT_REPORT;
SELECT 'dbo.ACCIDENT_LOCATION' AS table_name, COUNT(*) AS current_rows, 46 AS sample_rows, COUNT(CASE WHEN location_id BETWEEN 'LOC5001' AND 'LOC6041' THEN 1 END) AS conflicts FROM dbo.ACCIDENT_LOCATION;
