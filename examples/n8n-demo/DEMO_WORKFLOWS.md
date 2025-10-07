# n8n Demo Workflows - Complete Guide

This document provides a comprehensive overview of the 6 demo n8n workflows designed to generate realistic data for monitoring and integration testing.

**Quick Navigation:** [Main Demo README](README.md) | [Quick Start](QUICK_START.md) | [Workflows Directory](workflows/README.md) | [Credentials Setup](CREDENTIALS_GUIDE.md) | [Back to Repository](../../README.md)

## Quick Start

1. **Run the setup script:**

   ```bash
   ./setup-demo.sh
   ```

2. **Access n8n:** http://localhost:5678

3. **Import workflows:** Go to n8n → Workflows → Import → Select JSON files from `workflows/` directory

4. **Activate workflows:** Enable each workflow to start generating data

## Demo Workflows Overview

### 1. **Weather Monitor** ️

- **Trigger:** Cron (every hour)
- **Purpose:** Fetches weather data from OpenWeatherMap API
- **Data Generated:**
  - Temperature, humidity, pressure metrics
  - Weather descriptions and wind speed
  - Location-based data
- **Database Tables:** `weather_data`, `weather_metrics`
- **Notifications:** Slack alerts for successful data collection

### 2. **System Health Check**

- **Trigger:** Cron (every 5 minutes)
- **Purpose:** Monitors system resources and service health
- **Data Generated:**
  - Service availability (Prometheus, Redis, PostgreSQL, MongoDB)
  - Response times and health status
  - Overall system health metrics
- **Database Tables:** `health_checks`
- **Notifications:** Slack alerts for degraded health

### 3. **News Aggregator**

- **Trigger:** Cron (every 30 minutes)
- **Purpose:** Collects news headlines from NewsAPI
- **Data Generated:**
  - News articles with metadata
  - Sentiment analysis (positive/negative/neutral)
  - Article statistics (word count, images, etc.)
- **Database Tables:** `news_articles`, `news_metrics`
- **Notifications:** Slack summaries with sentiment distribution

### 4. **Crypto Price Tracker**

- **Trigger:** Cron (every 15 minutes)
- **Purpose:** Tracks cryptocurrency prices from CoinGecko API
- **Data Generated:**
  - Price data for 10 major cryptocurrencies
  - Market cap and volume metrics
  - Price change percentages and rankings
- **Database Tables:** `crypto_prices`, `crypto_summary`
- **Notifications:** Slack alerts for bullish/bearish trends

### 5. **Webhook Logger**

- **Trigger:** Webhook (http://localhost:5678/webhook/webhook-logger)
- **Purpose:** Logs incoming webhook data
- **Data Generated:**
  - Webhook request logs
  - Event data and metadata
  - Processing metrics
- **Database Tables:** `webhook_logs`, `webhook_events`, `webhook_metrics`
- **Notifications:** Slack alerts for each webhook received

### 6. **File Processor**

- **Trigger:** Cron (every 2 hours)
- **Purpose:** Processes sample files and extracts metadata
- **Data Generated:**
  - File metadata (size, type, content analysis)
  - Processing performance metrics
  - File quality indicators
- **Database Tables:** `file_metadata`, `file_metrics`
- **Notifications:** Slack alerts for large file processing

## ️ Database Schema

### Core Tables

- **weather_data** - Weather measurements
- **weather_metrics** - Aggregated weather data
- **health_checks** - System health status
- **news_articles** - News article data
- **news_metrics** - News aggregation metrics
- **crypto_prices** - Cryptocurrency price data
- **crypto_summary** - Market summary data
- **webhook_logs** - Webhook request logs
- **webhook_events** - Webhook event data
- **webhook_metrics** - Webhook processing metrics
- **file_metadata** - File processing metadata
- **file_metrics** - File processing performance

## Supporting Services

### **PostgreSQL** (Port: 5432)

- Primary database for all workflow data
- Persistent storage for metrics and logs
- User: `n8n`, Password: `n8n`, Database: `n8n`

### **Redis** (Port: 6379)

- Caching and message queuing
- Session storage for n8n
- Performance optimization

### **MongoDB** (Port: 27017)

- Document storage for unstructured data
- User: `admin`, Password: `password`

### **Elasticsearch** (Port: 9200)

- Search and analytics engine
- Log aggregation and analysis
- Full-text search capabilities

### **Prometheus** (Port: 9090)

- Metrics collection and storage
- Time-series database
- Monitoring and alerting

### **Grafana** (Port: 3000)

- Data visualization and dashboards
- User: `admin`, Password: `admin`
- Pre-built dashboards for monitoring

## Data Generation Patterns

### **Scheduled Data (Cron-based)**

- **Weather:** Every hour → ~24 records/day
- **Health Checks:** Every 5 minutes → ~288 records/day
- **News:** Every 30 minutes → ~48 records/day
- **Crypto:** Every 15 minutes → ~96 records/day
- **Files:** Every 2 hours → ~12 records/day

### **Event-driven Data**

- **Webhooks:** On-demand → Variable based on usage
- **Manual Triggers:** User-initiated → Variable

### **Total Daily Data Volume**

- **Database Records:** ~500-1000 records/day
- **Metrics Points:** ~2000-5000 points/day
- **Log Entries:** ~100-500 entries/day
- **Notifications:** ~50-100 Slack messages/day

## Use Cases

### **Integration Development**

- Test Datadog agent integrations
- Validate metric collection
- Debug data processing pipelines
- Performance testing

### **Monitoring Setup**

- Configure monitoring dashboards
- Set up alerting rules
- Test notification systems
- Validate data quality

### **Data Analysis**

- Analyze workflow performance
- Monitor system health
- Track data trends
- Generate reports

## API Keys (Optional)

The workflows are designed to work with demo data, but you can enhance them with real API keys:

### **OpenWeatherMap API**

- **Purpose:** Weather data collection
- **Get Key:** https://openweathermap.org/api
- **Usage:** Set `OPENWEATHER_API_KEY` in `.env` file

### **NewsAPI**

- **Purpose:** News article collection
- **Get Key:** https://newsapi.org/
- **Usage:** Set `NEWS_API_KEY` in `.env` file

### **Slack Webhook**

- **Purpose:** Notifications
- **Setup:** Create Slack app and bot token
- **Usage:** Set `SLACK_BOT_OAUTH_TOKEN` in `.env` file

## Troubleshooting

### **Common Issues**

1. **Workflows not running:**

   - Check n8n logs: `docker compose logs n8n`
   - Verify database connections
   - Check API key configurations

2. **Database connection errors:**

   - Ensure PostgreSQL is running: `docker compose ps postgres`
   - Check database credentials in `.env`
   - Verify network connectivity

3. **API rate limits:**

   - Some APIs have rate limits
   - Adjust workflow frequencies
   - Use demo data instead

4. **Memory issues:**
   - Monitor container resources: `docker stats`
   - Adjust service memory limits
   - Restart services if needed

### **Monitoring Commands**

```bash
# Check all services
docker compose ps

# View logs
docker compose logs -f n8n

# Check database
docker compose exec postgres psql -U n8n -d n8n

# Monitor resources
docker stats

# Restart services
docker compose restart
```

## Expected Metrics

### **System Metrics**

- CPU usage, memory consumption
- Database connection counts
- API response times
- Error rates and success rates

### **Business Metrics**

- Weather trends and patterns
- News sentiment analysis
- Cryptocurrency price movements
- File processing performance

### **Operational Metrics**

- Workflow execution times
- Data processing throughput
- Notification delivery rates
- System availability

## Success Indicators

### **Data Generation**

- All 6 workflows running
- 500+ database records per day
- 2000+ metrics points per day
- 50+ notifications per day

### **System Health**

- All services running
- Database connections stable
- API calls successful
- No critical errors

### **Monitoring**

- Prometheus collecting metrics
- Grafana dashboards functional
- Alerts configured
- Data visualization working

This demo setup provides a comprehensive environment for testing Datadog integrations with realistic, continuously generated data across multiple domains and use cases.
