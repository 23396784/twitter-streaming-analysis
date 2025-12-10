-- ============================================================
-- Twitter Streaming Data Analysis - Hive Queries
-- Author: Victor Prefa
-- Description: Real-time Tweet Analysis Using Hadoop & Hive
-- ============================================================

-- ============================================================
-- 1. CREATE EXTERNAL TABLE FOR TWITTER DATA
-- ============================================================
-- This creates a Hive external table that reads JSON-formatted
-- Twitter data stored in HDFS

CREATE EXTERNAL TABLE IF NOT EXISTS twitter_data (
    id BIGINT,
    created_at STRING,
    text STRING,
    user STRUCT<screen_name:STRING, followers_count:BIGINT>,
    retweet_count INT,
    lang STRING,
    place STRUCT<country:STRING>
)
ROW FORMAT SERDE 'org.apache.hive.hcatalog.data.JsonSerDe'
LOCATION '/user/hduser/twitterdata/';

-- ============================================================
-- 2. CREATE PARSED VIEW FOR EASIER QUERYING
-- ============================================================
-- Flattens the nested structure for simpler queries

CREATE VIEW IF NOT EXISTS twitter_parsed AS
SELECT 
    id,
    created_at,
    text,
    user.screen_name AS user_name,
    user.followers_count AS followers_count,
    retweet_count,
    lang,
    place.country AS country,
    hour(from_unixtime(unix_timestamp(created_at, "EEE MMM dd HH:mm:ss Z yyyy"))) AS tweet_hour
FROM twitter_data;

-- ============================================================
-- 3. TOP INFLUENTIAL USERS BY FOLLOWER COUNT
-- ============================================================
-- Objective: Find the most influential personalities on Twitter

SELECT 
    user_name,
    followers_count
FROM twitter_parsed
GROUP BY user_name, followers_count
ORDER BY followers_count DESC
LIMIT 10;

-- ============================================================
-- 4. TOP 5 TRENDING TOPICS (Most Frequent Words)
-- ============================================================
-- Objective: Find words that occur most frequently in tweets

SELECT 
    word, 
    COUNT(*) AS word_count
FROM twitter_parsed
LATERAL VIEW explode(split(lower(text), '\\s+')) words AS word
WHERE length(word) > 3
  AND word NOT IN ('the', 'and', 'for', 'that', 'this', 'with', 'from', 'have', 'will', 'been')
GROUP BY word 
ORDER BY word_count DESC 
LIMIT 5;

-- ============================================================
-- 5. SENTIMENT ANALYSIS (iPhone Related Tweets)
-- ============================================================
-- Objective: Classify tweets mentioning "iPhone" by sentiment
-- Using rule-based keyword matching

SELECT 
    tweet_hour,
    CASE 
        WHEN lower(text) LIKE '%love%' OR lower(text) LIKE '%great%' OR lower(text) LIKE '%amazing%' 
             OR lower(text) LIKE '%awesome%' OR lower(text) LIKE '%excellent%' OR lower(text) LIKE '%best%'
        THEN 'Positive'
        WHEN lower(text) LIKE '%hate%' OR lower(text) LIKE '%bad%' OR lower(text) LIKE '%terrible%' 
             OR lower(text) LIKE '%worst%' OR lower(text) LIKE '%awful%' OR lower(text) LIKE '%sucks%'
        THEN 'Negative'
        ELSE 'Neutral'
    END AS sentiment,
    COUNT(*) AS tweet_count
FROM twitter_parsed
WHERE lower(text) LIKE '%iphone%'
GROUP BY tweet_hour, 
    CASE 
        WHEN lower(text) LIKE '%love%' OR lower(text) LIKE '%great%' OR lower(text) LIKE '%amazing%' 
             OR lower(text) LIKE '%awesome%' OR lower(text) LIKE '%excellent%' OR lower(text) LIKE '%best%'
        THEN 'Positive'
        WHEN lower(text) LIKE '%hate%' OR lower(text) LIKE '%bad%' OR lower(text) LIKE '%terrible%' 
             OR lower(text) LIKE '%worst%' OR lower(text) LIKE '%awful%' OR lower(text) LIKE '%sucks%'
        THEN 'Negative'
        ELSE 'Neutral'
    END
ORDER BY tweet_hour, sentiment;

-- ============================================================
-- 6. GEO-BASED ANALYSIS - Top Countries by Tweet Volume
-- ============================================================
-- Objective: Identify top 5 countries with most tweets

SELECT 
    country, 
    COUNT(*) AS tweet_count
FROM twitter_parsed
WHERE country IS NOT NULL
GROUP BY country 
ORDER BY tweet_count DESC 
LIMIT 5;

-- ============================================================
-- 7. TOP TWEETING USERS (Most Active)
-- ============================================================
-- Objective: Find the top 5 most active users

SELECT 
    user_name, 
    COUNT(*) AS tweet_count
FROM twitter_parsed
GROUP BY user_name 
ORDER BY tweet_count DESC 
LIMIT 5;

-- ============================================================
-- 8. LANGUAGE-BASED ANALYSIS
-- ============================================================
-- Objective: Find tweet counts by language (top 5)

SELECT 
    lang, 
    COUNT(*) AS tweet_count
FROM twitter_parsed
GROUP BY lang 
ORDER BY tweet_count DESC 
LIMIT 5;

-- ============================================================
-- 9. MOST POPULAR TWEETS (Most Retweeted - iPhone Related)
-- ============================================================
-- Objective: Get top 5 most retweeted iPhone-related tweets

SELECT 
    text, 
    user_name, 
    retweet_count
FROM twitter_parsed
WHERE lower(text) LIKE '%iphone%'
ORDER BY retweet_count DESC 
LIMIT 5;

-- ============================================================
-- 10. HOURLY TWEET DISTRIBUTION
-- ============================================================
-- Objective: Analyze tweet volume by hour of day

SELECT 
    tweet_hour,
    COUNT(*) AS tweet_count
FROM twitter_parsed
GROUP BY tweet_hour
ORDER BY tweet_hour;

-- ============================================================
-- 11. USER ENGAGEMENT METRICS
-- ============================================================
-- Objective: Calculate average retweets per user

SELECT 
    user_name,
    COUNT(*) AS total_tweets,
    SUM(retweet_count) AS total_retweets,
    ROUND(AVG(retweet_count), 2) AS avg_retweets_per_tweet
FROM twitter_parsed
GROUP BY user_name
HAVING COUNT(*) > 1
ORDER BY avg_retweets_per_tweet DESC
LIMIT 10;

-- ============================================================
-- 12. DATASET SUMMARY STATISTICS
-- ============================================================
-- Objective: Get overview statistics of the dataset

SELECT 
    COUNT(*) AS total_tweets,
    COUNT(DISTINCT user_name) AS unique_users,
    COUNT(DISTINCT country) AS unique_countries,
    COUNT(DISTINCT lang) AS unique_languages,
    SUM(retweet_count) AS total_retweets,
    MAX(followers_count) AS max_followers
FROM twitter_parsed;

-- ============================================================
-- END OF QUERIES
-- ============================================================
