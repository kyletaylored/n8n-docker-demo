-- Database schema for n8n demo workflows
-- This script creates all necessary tables for the demo workflows

-- Weather Monitor tables
CREATE TABLE IF NOT EXISTS weather_data (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    city VARCHAR(100) NOT NULL,
    temperature DECIMAL(5,2),
    humidity INTEGER,
    pressure DECIMAL(7,2),
    description VARCHAR(255),
    wind_speed DECIMAL(5,2),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS weather_metrics (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    city VARCHAR(100) NOT NULL,
    temperature DECIMAL(5,2),
    humidity INTEGER,
    pressure DECIMAL(7,2),
    wind_speed DECIMAL(5,2),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- System Health Check tables
CREATE TABLE IF NOT EXISTS health_checks (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    service VARCHAR(100) NOT NULL,
    status VARCHAR(50) NOT NULL,
    response_time DECIMAL(10,3),
    healthy BOOLEAN,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- News Aggregator tables
CREATE TABLE IF NOT EXISTS news_articles (
    id SERIAL PRIMARY KEY,
    title TEXT,
    description TEXT,
    url TEXT,
    published_at TIMESTAMP WITH TIME ZONE,
    source VARCHAR(255),
    author VARCHAR(255),
    url_to_image TEXT,
    word_count INTEGER,
    has_image BOOLEAN,
    is_recent BOOLEAN,
    sentiment VARCHAR(20),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS news_metrics (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    total_articles INTEGER,
    recent_articles INTEGER,
    articles_with_images INTEGER,
    average_word_count DECIMAL(10,2),
    positive_sentiment INTEGER,
    negative_sentiment INTEGER,
    neutral_sentiment INTEGER,
    unique_sources INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Crypto Price Tracker tables
CREATE TABLE IF NOT EXISTS crypto_prices (
    id SERIAL PRIMARY KEY,
    coin_id VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(20,8),
    change_24h DECIMAL(10,4),
    volume_24h DECIMAL(20,2),
    market_cap DECIMAL(20,2),
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    price_change_percent DECIMAL(10,4),
    is_positive_change BOOLEAN,
    volume_rank INTEGER,
    market_cap_rank INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS crypto_summary (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    total_market_cap DECIMAL(20,2),
    total_volume DECIMAL(20,2),
    average_change DECIMAL(10,4),
    positive_changes INTEGER,
    negative_changes INTEGER,
    top_gainer VARCHAR(100),
    top_gainer_change DECIMAL(10,4),
    top_loser VARCHAR(100),
    top_loser_change DECIMAL(10,4),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Webhook Logger tables
CREATE TABLE IF NOT EXISTS webhook_logs (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    method VARCHAR(10),
    content_type VARCHAR(255),
    user_agent TEXT,
    ip_address VARCHAR(45),
    body_size INTEGER,
    has_query BOOLEAN,
    is_json BOOLEAN,
    event_type VARCHAR(100),
    source VARCHAR(255),
    webhook_id VARCHAR(255),
    webhook_timestamp TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS webhook_events (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    event_type VARCHAR(100),
    source VARCHAR(255),
    webhook_id VARCHAR(255),
    data JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS webhook_metrics (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    event_type VARCHAR(100),
    source VARCHAR(255),
    body_size INTEGER,
    processing_time DECIMAL(10,3),
    is_recent BOOLEAN,
    has_id BOOLEAN,
    has_timestamp BOOLEAN,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- File Processor tables
CREATE TABLE IF NOT EXISTS file_metadata (
    id SERIAL PRIMARY KEY,
    filename VARCHAR(255) NOT NULL,
    type VARCHAR(50),
    size INTEGER,
    timestamp TIMESTAMP WITH TIME ZONE,
    is_large BOOLEAN,
    is_json BOOLEAN,
    is_text BOOLEAN,
    is_csv BOOLEAN,
    line_count INTEGER,
    word_count INTEGER,
    char_count INTEGER,
    processed_at TIMESTAMP WITH TIME ZONE,
    processing_time DECIMAL(10,3),
    status VARCHAR(50),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS file_metrics (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    file_type VARCHAR(50),
    file_size INTEGER,
    processing_time DECIMAL(10,3),
    is_large BOOLEAN,
    throughput DECIMAL(15,6),
    efficiency DECIMAL(15,6),
    has_content BOOLEAN,
    is_well_formed BOOLEAN,
    processed_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_weather_data_timestamp ON weather_data(timestamp);
CREATE INDEX IF NOT EXISTS idx_health_checks_timestamp ON health_checks(timestamp);
CREATE INDEX IF NOT EXISTS idx_news_articles_published_at ON news_articles(published_at);
CREATE INDEX IF NOT EXISTS idx_crypto_prices_timestamp ON crypto_prices(timestamp);
CREATE INDEX IF NOT EXISTS idx_webhook_logs_timestamp ON webhook_logs(timestamp);
CREATE INDEX IF NOT EXISTS idx_file_metadata_timestamp ON file_metadata(timestamp);

-- Grant permissions
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO n8n;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO n8n;
