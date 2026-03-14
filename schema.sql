-- Drop and recreate tables for a clean slate
DROP TABLE IF EXISTS subscriptions;
DROP TABLE IF EXISTS posts;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id          SERIAL PRIMARY KEY,
    username    TEXT NOT NULL,
    email       TEXT NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL
);

CREATE TABLE posts (
    id          BIGSERIAL PRIMARY KEY,
    author_id   INT NOT NULL,
    body        TEXT NOT NULL,
    status      TEXT NOT NULL DEFAULT 'published',
    created_at  TIMESTAMPTZ NOT NULL
);

CREATE TABLE subscriptions (
    id                    BIGSERIAL PRIMARY KEY,
    patron_id             INT NOT NULL,
    creator_id            INT NOT NULL,
    status                TEXT NOT NULL DEFAULT 'active', -- active | past_due | cancelled
    current_period_start  TIMESTAMPTZ NOT NULL,
    current_period_end    TIMESTAMPTZ NOT NULL,
    created_at            TIMESTAMPTZ NOT NULL
);
