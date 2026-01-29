EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) 
FROM app_logs 
WHERE created_at > NOW() - INTERVAL '7 days';