-- ============================================================
-- Query Performance Demo
-- Work through these steps in order to see the effect of
-- indexing on query performance.
-- ============================================================


-- ============================================================
-- STEP 0: Check what we're working with
-- ============================================================

SELECT 'users'         AS table_name, COUNT(*) FROM users
UNION ALL
SELECT 'posts'         AS table_name, COUNT(*) FROM posts
UNION ALL
SELECT 'subscriptions' AS table_name, COUNT(*) FROM subscriptions;

-- Check existing indexes
SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename = 'posts';


-- ============================================================
-- STEP 1: Run the slow query (no index on author_id)
-- Expected: Seq Scan, 1-5 seconds
-- ============================================================

EXPLAIN ANALYZE
SELECT id, body, created_at
FROM posts
WHERE author_id = 1
ORDER BY created_at DESC
LIMIT 50;

-- What to look for:
--   Seq Scan on posts        <- scanning every row
--   Rows Removed by Filter   <- vast majority of rows discarded
--   Execution Time: 1000ms+  <- slow


-- ============================================================
-- STEP 2: Add a single-column index on author_id
-- ============================================================

CREATE INDEX idx_posts_author ON posts(author_id);

-- Re-run the query
EXPLAIN ANALYZE
SELECT id, body, created_at
FROM posts
WHERE author_id = 1
ORDER BY created_at DESC
LIMIT 50;

-- What to look for:
--   Index Scan               <- now using the index (good)
--   Sort                     <- but Postgres still has to sort results by created_at
--   Execution Time: 200-800ms  <- better but not great for a celebrity user


-- ============================================================
-- STEP 3: Replace with a composite index (author_id + created_at)
-- ============================================================

DROP INDEX idx_posts_author;
CREATE INDEX CONCURRENTLY idx_posts_author_time ON posts(author_id, created_at DESC);

-- Re-run the query
EXPLAIN ANALYZE
SELECT id, body, created_at
FROM posts
WHERE author_id = 1
ORDER BY created_at DESC
LIMIT 50;

-- What to look for:
--   Index Scan using idx_posts_author_time  <- uses composite index
--   NO Sort step                            <- results come pre-sorted
--   Execution Time: 1-5ms                  <- dramatically faster


-- ============================================================
-- STEP 4: Try a regular user (fewer posts) vs celebrity (user 1-20)
-- ============================================================

-- Celebrity user (many posts)
EXPLAIN ANALYZE
SELECT id, body, created_at
FROM posts
WHERE author_id = 5
ORDER BY created_at DESC
LIMIT 50;

-- Regular user (fewer posts)
EXPLAIN ANALYZE
SELECT id, body, created_at
FROM posts
WHERE author_id = 5000
ORDER BY created_at DESC
LIMIT 50;

-- Both should be fast now — the composite index handles both cases well


-- ============================================================
-- STEP 5: Content gating query (subscriptions)
-- ============================================================

-- Find active subscriptions for a patron — no index
EXPLAIN ANALYZE
SELECT s.id, s.creator_id, s.status
FROM subscriptions s
WHERE s.patron_id = 1000
  AND s.status = 'active'
  AND s.current_period_end > NOW();

-- Add a composite index for this access pattern
CREATE INDEX CONCURRENTLY idx_subs_patron_status
    ON subscriptions(patron_id, status)
    WHERE status = 'active';  -- partial index: only active subscriptions

-- Re-run
EXPLAIN ANALYZE
SELECT s.id, s.creator_id, s.status
FROM subscriptions s
WHERE s.patron_id = 1000
  AND s.status = 'active'
  AND s.current_period_end > NOW();


-- ============================================================
-- STEP 6: pg_stat_user_tables — check seq scan counts
-- ============================================================

-- Run after doing the queries above to see seq_scan vs idx_scan counts
SELECT
    relname          AS table_name,
    seq_scan,
    idx_scan,
    n_live_tup       AS live_rows
FROM pg_stat_user_tables
WHERE relname IN ('posts', 'users', 'subscriptions')
ORDER BY seq_scan DESC;


-- ============================================================
-- STEP 7: Cleanup (run when done)
-- ============================================================

-- DROP INDEX idx_posts_author_time;
-- DROP INDEX idx_subs_patron_status;
-- DROP TABLE subscriptions;
-- DROP TABLE posts;
-- DROP TABLE users;
