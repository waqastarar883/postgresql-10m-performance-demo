CREATE TABLE app_logs (
    id SERIAL PRIMARY KEY,
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL,
    severity TEXT NOT NULL,
    message TEXT,
    metadata JSONB
);

-- 2. Insert 10 Million rows IN CHRONOLOGICAL ORDER
-- Note: We generate the timestamp so it increases strictly from 1 year ago to today.
INSERT INTO app_logs (created_at, severity, message, metadata)
SELECT
    timestamp '2023-01-01 00:00:00' + (i * interval '3 seconds') as created_at,
    (ARRAY['INFO', 'WARN', 'ERROR'])[floor(random() * 3 + 1)] as severity,
    'Log entry ' || i,
    '{}'::jsonb
FROM generate_series(1, 10000000) AS t(i);

-- 3. Update Statistics
VACUUM ANALYZE app_logs;

-- 4. Check Correlation (It should be 1.0 now)
SELECT correlation 
FROM pg_stats 
WHERE tablename = 'app_logs' AND attname = 'created_at';