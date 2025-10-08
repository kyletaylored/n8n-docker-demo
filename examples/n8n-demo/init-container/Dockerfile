FROM alpine:3.19

# Install required tools
RUN apk add --no-cache \
    curl \
    jq \
    bash \
    postgresql-client

# Copy initialization scripts
COPY scripts/ /scripts/
RUN chmod +x /scripts/*.sh

# Set working directory
WORKDIR /scripts

# Entry point
ENTRYPOINT ["/scripts/init.sh"]

