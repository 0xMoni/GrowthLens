-- GrowthLens - PostgreSQL schema (synthetic dating-app data)
-- Run:  psql -d growthlens -f sql/schema.sql

DROP TABLE IF EXISTS subscriptions, user_activity, users, campaigns CASCADE;

CREATE TABLE campaigns (
    campaign_id    INT PRIMARY KEY,
    channel        TEXT        NOT NULL CHECK (channel IN ('Instagram','Google','Organic','Referral','Others')),
    campaign_name  TEXT        NOT NULL UNIQUE,
    start_date     DATE        NOT NULL,
    end_date       DATE        NOT NULL CHECK (end_date >= start_date),
    spend_inr      NUMERIC(12,2) NOT NULL CHECK (spend_inr >= 0)
);

CREATE TABLE users (
    user_id                 INT PRIMARY KEY,
    install_date            DATE    NOT NULL,
    channel                 TEXT    NOT NULL,
    campaign_id             INT     NOT NULL REFERENCES campaigns(campaign_id),
    city                    TEXT    NOT NULL,
    gender                  TEXT    NOT NULL CHECK (gender IN ('Male','Female','Non-binary')),
    age                     INT     CHECK (age BETWEEN 18 AND 70),       -- NULL = unknown
    device_os               TEXT    NOT NULL CHECK (device_os IN ('Android','iOS')),
    registered_date         DATE,                                       -- NULL = installed, never registered
    profile_completed_date  DATE,
    photo_verified          BOOLEAN NOT NULL DEFAULT FALSE
);

-- one row per user per day the user opened the app
CREATE TABLE user_activity (
    user_id         INT  NOT NULL REFERENCES users(user_id),
    activity_date   DATE NOT NULL,
    sessions        INT  NOT NULL CHECK (sessions > 0),
    minutes_in_app  NUMERIC(7,1) NOT NULL CHECK (minutes_in_app >= 0),
    likes_sent      INT  NOT NULL,
    matches         INT  NOT NULL,
    messages_sent   INT  NOT NULL,
    PRIMARY KEY (user_id, activity_date)
);

CREATE TABLE subscriptions (
    subscription_id INT PRIMARY KEY,
    user_id         INT  NOT NULL REFERENCES users(user_id),
    plan            TEXT NOT NULL CHECK (plan IN ('1 Month','3 Months','6 Months')),
    start_date      DATE NOT NULL,
    end_date        DATE NOT NULL,
    amount_inr      NUMERIC(10,2) NOT NULL,
    status          TEXT NOT NULL CHECK (status IN ('active','expired','renewed'))
);

CREATE INDEX idx_users_install   ON users(install_date);
CREATE INDEX idx_users_channel   ON users(channel, campaign_id);
CREATE INDEX idx_activity_date   ON user_activity(activity_date);
CREATE INDEX idx_subs_user       ON subscriptions(user_id, start_date);
