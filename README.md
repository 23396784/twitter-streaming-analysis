# twitter-streaming-analysis
Real-time Twitter data analysis using Apache Hadoop and Hive
# Twitter Streaming Data Analysis

![Hadoop](https://img.shields.io/badge/Apache-Hadoop-yellow?style=flat&logo=apache)
![Hive](https://img.shields.io/badge/Apache-Hive-orange?style=flat&logo=apache)
![HDFS](https://img.shields.io/badge/Storage-HDFS-blue)
![JSON](https://img.shields.io/badge/Format-JSON-green)

## 📋 Project Overview

Real-time Twitter data analysis using **Apache Hadoop** and **Hive** to extract meaningful insights about influential users, trending topics, sentiment patterns, geographic distribution, and language preferences from streamed tweets.

### 🎯 Objectives

- Identify influential personalities on Twitter based on follower count
- Discover trending topics and keywords from tweet corpus
- Perform sentiment analysis (Positive, Negative, Neutral)
- Analyze geographic distribution of tweets by country
- Find most active users and tweeting patterns
- Conduct language-based analysis
- Identify most popular/retweeted content

## 🛠️ Technical Architecture

### Technology Stack

| Component | Technology |
|-----------|------------|
| Data Storage | HDFS (Hadoop Distributed File System) |
| Query Engine | Apache Hive |
| Data Format | JSON (using JsonSerDe) |
| Data Location | `/user/hduser/twitterdata/` |

### Hive Table Schema

```sql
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
```

## 📊 Dataset

- **Sample Size:** 1,000 tweets
- **Format:** JSON
- **Storage:** HDFS
- **Fields:** Tweet ID, Created At, Text, User Info, Retweet Count, Language, Location

## 🔍 Analysis Performed

### 1. Top Influential Users

Identified most influential personalities based on follower count:

| Rank | User | Followers |
|------|------|-----------|
| 1 | Elon Musk | 150,000,000 |
| 2 | Cristiano Ronaldo | 100,000,000 |
| 3 | Bill Gates | 60,000,000 |
| 4 | NASA | 45,000,000 |

### 2. Trending Topics Analysis

```sql
SELECT word, COUNT(*) AS word_count
FROM twitter_parsed
LATERAL VIEW explode(split(lower(text), '\\s+')) words AS word
WHERE length(word) > 3
GROUP BY word 
ORDER BY word_count DESC 
LIMIT 5;
```

### 3. Sentiment Analysis (iPhone Tweets)

| Tweet Hour | Sentiment | Tweet Count |
|------------|-----------|-------------|
| 11 | Neutral | 674 |

Rule-based sentiment classification using keyword matching for positive/negative/neutral categorization.

### 4. Geographic Analysis

Top countries by tweet volume identified using:

```sql
SELECT country, COUNT(*) as tweet_count
FROM twitter_parsed
WHERE country IS NOT NULL
GROUP BY country 
ORDER BY tweet_count DESC 
LIMIT 5;
```

### 5. Language Distribution

Analysis of tweets across different languages to identify top 5 languages by volume.

### 6. Most Popular Tweets

Identified top retweeted content related to specific keywords (e.g., "iPhone").

## 📈 Visualizations

The project includes various data visualizations:

- 📊 Bar charts for influential users by follower count
- 🗺️ Geographic heat maps for country-based tweet distribution
- 🌐 Language distribution charts
- 😊 Sentiment analysis pie charts
- ☁️ Trending topics word cloud

## 🔑 Key Findings

| Analysis Category | Key Finding |
|-------------------|-------------|
| Most Influential User | Elon Musk (150M followers) |
| iPhone Tweet Sentiment | 674 tweets, 100% Neutral |
| Sample Dataset Size | 1,000 tweets |
| Unique Influential Users | 4 users identified |

## 💡 Conclusions

1. **Successful Implementation:** Real-time Twitter data analysis using Hadoop and Hive infrastructure
2. **Influential Users:** Tech leaders and celebrities dominate Twitter influence
3. **Sentiment Analysis:** Rule-based classification implemented using keyword matching
4. **Scalability:** Architecture can scale to handle millions of tweets for production-level analysis
5. **Visualization:** Multiple visualization types created for effective insight presentation

## 🚀 Future Enhancements

- Implement ML-based sentiment analysis for improved accuracy
- Use Apache Kafka for true real-time streaming
- Add NLP for better topic extraction
- Implement time-series analysis for trend detection
- Create interactive dashboards for real-time monitoring

## 📁 Project Structure

```
twitter-streaming-analysis/
├── README.md
├── hive_queries.sql
├── Twitter_Streaming_Analysis_Report.pdf
├── Twitter_Streaming_Data_Analysis_Presentation.pptx
└── visualizations/
    └── (chart images)
```

## 🔧 How to Run

1. **Set up Hadoop cluster** with HDFS configured
2. **Install Apache Hive** with JsonSerDe support
3. **Load Twitter data** to HDFS location
4. **Create Hive table** using the provided schema
5. **Run analysis queries** from `hive_queries.sql`

## 👤 Author

**Victor Prefa**
- Medical Doctor | Data Scientist
- MSc Data Science & Business Analytics
- GitHub: [@23396784](https://github.com/23396784)
- LinkedIn: [victor-prefa-99810929](https://linkedin.com/in/victor-prefa-99810929)

## 📄 License

This project is for educational purposes as part of the MSc Data Science program.

---

*This project demonstrates big data processing capabilities using the Hadoop ecosystem for social media analytics.*
