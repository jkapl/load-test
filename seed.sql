-- ============================================================
-- Seed data — takes ~2-4 minutes to run
-- Generates:
--   10,000 users
--   ~10,000,000 posts (skewed: users 1-20 are "celebrities")
--   500,000 subscriptions
-- ============================================================

-- Users
INSERT INTO users (username, email, created_at)
SELECT
    'user_' || i,
    'user_' || i || '@example.com',
    NOW() - (random() * INTERVAL '730 days')
FROM generate_series(1, 10000) i;

-- Regular posts: random authors across all 10k users
INSERT INTO posts (author_id, body, status, created_at)
SELECT
    (random() * 9999 + 1)::int,
    md5(random()::text),
    CASE WHEN random() > 0.05 THEN 'published' ELSE 'draft' END,
    NOW() - (random() * INTERVAL '730 days')
FROM generate_series(1, 9500000) i;

-- Celebrity posts: concentrated on users 1-20 (high follower accounts)
-- These users have ~25000 posts each vs ~950 average for regular users
INSERT INTO posts (author_id, body, status, created_at)
SELECT
    (random() * 19 + 1)::int,
    md5(random()::text),
    'published',
    NOW() - (random() * INTERVAL '730 days')
FROM generate_series(1, 500000) i;

-- Subscriptions: patrons (users 500-10000) subscribed to creators (users 1-200)
INSERT INTO subscriptions (patron_id, creator_id, status, current_period_start, current_period_end, created_at)
SELECT
    (random() * 9499 + 500)::int,          -- patron: users 500-10000
    (random() * 199 + 1)::int,             -- creator: users 1-200
    CASE
        WHEN random() > 0.1 THEN 'active'
        WHEN random() > 0.5 THEN 'past_due'
        ELSE 'cancelled'
    END,
    NOW() - INTERVAL '30 days',
    NOW() + INTERVAL '1 day',
    NOW() - (random() * INTERVAL '365 days')
FROM generate_series(1, 500000) i;

-- Confirm row counts
SELECT 'users'         AS table_name, COUNT(*) FROM users
UNION ALL
SELECT 'posts'         AS table_name, COUNT(*) FROM posts
UNION ALL
SELECT 'subscriptions' AS table_name, COUNT(*) FROM subscriptions;
