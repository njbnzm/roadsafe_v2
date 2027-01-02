SELECT 'CASE_EVIDENCE' AS table_name, COUNT(*) AS current_rows, 92 AS sample_rows, COUNT(CASE WHEN evidence_id BETWEEN 'EVD5001' AND 'EVD6654' THEN 1 END) AS conflicts FROM CASE_EVIDENCE;
SELECT 'CASE_STATEMENT' AS table_name, COUNT(*) AS current_rows, 59 AS sample_rows, COUNT(CASE WHEN case_statement_id BETWEEN 'STM5001' AND 'STM6269' THEN 1 END) AS conflicts FROM CASE_STATEMENT;
