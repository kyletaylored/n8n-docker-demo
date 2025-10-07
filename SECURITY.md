# Security Best Practices

This document outlines security best practices for the n8n Integration Development & Demo Repository.

**Quick Navigation:** [Main README](README.md) | [n8n Demo](examples/n8n-demo/README.md) | [Credentials Guide](examples/n8n-demo/CREDENTIALS_GUIDE.md) | [.gitignore](.gitignore)

## Table of Contents

- [Environment Variables and Secrets](#environment-variables-and-secrets)
- [API Keys and Credentials](#api-keys-and-credentials)
- [Docker Security](#docker-security)
- [n8n Security](#n8n-security)
- [Datadog Integration Security](#datadog-integration-security)
- [Git Security](#git-security)
- [Network Security](#network-security)
- [Incident Response](#incident-response)

## Environment Variables and Secrets

### Never Commit Secrets

**NEVER commit the following to git:**

- `.env` files (except `.env.example`)
- API keys or tokens
- Passwords or credentials
- Private keys or certificates
- Database connection strings with credentials

### Use .env.example as Template

```bash
# Good: Template without real values
cp env.example .env

# Bad: Committing .env with real credentials
git add .env  # DON'T DO THIS
```

### Environment Variable Best Practices

1. **Use Strong Passwords**

   ```bash
   # Bad
   POSTGRES_PASSWORD=password

   # Good
   POSTGRES_PASSWORD=$(openssl rand -base64 32)
   ```

2. **Rotate Credentials Regularly**

   - Change passwords every 90 days
   - Rotate API keys quarterly
   - Update tokens after team member changes

3. **Use Different Credentials Per Environment**

   ```bash
   # Development
   .env.dev

   # Staging
   .env.staging

   # Production
   .env.prod
   ```

## API Keys and Credentials

### Obtaining API Keys Securely

1. **OpenWeather API**

   - Use free tier for development
   - Restrict by domain/IP in production
   - Monitor usage for anomalies

2. **News API**

   - Keep keys separate per environment
   - Set rate limits
   - Monitor for unauthorized usage

3. **Slack Bot Tokens**
   - Use minimal required scopes
   - Create separate bots for dev/prod
   - Rotate tokens if compromised

### Storing Credentials

**DO:**

- Store in `.env` files (gitignored)
- Use environment variables
- Use secret management tools (Vault, AWS Secrets Manager)
- Encrypt at rest

**DON'T:**

- Hardcode in source files
- Commit to version control
- Share via email or chat
- Store in plain text files

### Credential Management in n8n

```bash
# Create credentials from environment variables
./scripts/create-credentials-from-env.sh

# Credentials are encrypted by n8n automatically
# But still protect the .env file
chmod 600 .env
```

## Docker Security

### Container Security

1. **Don't Run as Root**

   ```yaml
   # In docker-compose.yml
   user: "1000:1000"
   ```

2. **Limit Container Resources**

   ```yaml
   services:
     n8n:
       deploy:
         resources:
           limits:
             cpus: "2"
             memory: 2G
   ```

3. **Use Read-Only Filesystems Where Possible**
   ```yaml
   services:
     n8n:
       read_only: true
       tmpfs:
         - /tmp
   ```

### Network Security

1. **Don't Expose Unnecessary Ports**

   ```yaml
   # Bad: Exposes database to host
   ports:
     - "5432:5432"

   # Good: Only internal network
   expose:
     - "5432"
   ```

2. **Use Internal Networks**
   ```yaml
   networks:
     internal:
       internal: true # No external access
   ```

### Volume Security

1. **Set Proper Permissions**

   ```bash
   chmod 755 ./data
   chmod 700 ./data/postgres
   ```

2. **Encrypt Sensitive Volumes**
   ```bash
   # Use encrypted volumes for production
   docker volume create --driver local \
     --opt type=tmpfs \
     --opt device=tmpfs \
     --opt o=size=1g,uid=1000,mode=700 \
     encrypted_data
   ```

## n8n Security

### n8n Configuration

1. **Enable Security Settings**

   ```bash
   # In .env
   N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS=true
   N8N_BLOCK_ENV_ACCESS_IN_NODE=true
   ```

2. **Use HTTPS in Production**

   ```bash
   N8N_PROTOCOL=https
   N8N_SSL_KEY=/path/to/key.pem
   N8N_SSL_CERT=/path/to/cert.pem
   ```

3. **Set Up Authentication**
   ```bash
   N8N_BASIC_AUTH_ACTIVE=true
   N8N_BASIC_AUTH_USER=admin
   N8N_BASIC_AUTH_PASSWORD=$(openssl rand -base64 32)
   ```

### Workflow Security

1. **Validate Input Data**

   - Always validate webhook inputs
   - Sanitize user-provided data
   - Use type checking

2. **Limit Workflow Permissions**

   - Use least privilege principle
   - Restrict API access
   - Limit database permissions

3. **Audit Workflow Executions**
   - Review execution logs regularly
   - Monitor for suspicious activity
   - Set up alerts for failures

## Datadog Integration Security

### API Key Management

1. **Use Separate Keys**

   ```bash
   # Development
   DD_API_KEY=dev_key_here

   # Production
   DD_API_KEY=prod_key_here
   ```

2. **Restrict Key Permissions**

   - Use read-only keys where possible
   - Limit scope to required metrics
   - Rotate keys regularly

3. **Monitor Key Usage**
   - Track API calls
   - Set up alerts for unusual activity
   - Review access logs

### Integration Security

1. **Validate Data Before Sending**

   ```python
   # In your integration check
   def check(self, instance):
       # Validate configuration
       if not self.validate_config(instance):
           raise ConfigurationError("Invalid configuration")

       # Sanitize data
       data = self.sanitize_metrics(raw_data)

       # Send to Datadog
       self.gauge('metric.name', data)
   ```

2. **Use TLS for All Connections**

   ```python
   # Always use HTTPS
   response = requests.get(
       'https://api.example.com',
       verify=True,  # Verify SSL certificates
       timeout=10
   )
   ```

3. **Handle Errors Securely**
   ```python
   try:
       result = api_call()
   except Exception as e:
       # Don't log sensitive data
       self.log.error("API call failed", exc_info=False)
       # Don't expose internal details
       raise CheckException("Service unavailable")
   ```

## Git Security

### Pre-Commit Checks

1. **Install Pre-Commit Hooks**

   ```bash
   # Install pre-commit
   pip install pre-commit

   # Set up hooks
   pre-commit install
   ```

2. **Scan for Secrets**
   ```bash
   # Use tools like git-secrets or gitleaks
   git secrets --scan
   ```

### .gitignore Best Practices

The `.gitignore` file in this repository includes:

- All environment files (`.env`, `.env.*`)
- Credential files
- API keys and certificates
- Database files
- Docker data volumes
- Backup files with potentially sensitive data

### If You Accidentally Commit Secrets

1. **Immediately Rotate the Compromised Credentials**
2. **Remove from Git History**
   ```bash
   # Use BFG Repo-Cleaner or git filter-branch
   bfg --replace-text passwords.txt
   git push --force
   ```
3. **Notify Your Team**
4. **Review Access Logs**

## Network Security

### Firewall Rules

1. **Restrict Access to Services**

   ```bash
   # Only allow localhost access
   sudo ufw allow from 127.0.0.1 to any port 5678
   ```

2. **Use VPN for Remote Access**
   - Don't expose services directly to internet
   - Use VPN or SSH tunnels
   - Implement IP whitelisting

### TLS/SSL

1. **Use HTTPS for All External Access**

   ```bash
   # Generate self-signed cert for development
   openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
     -keyout key.pem -out cert.pem
   ```

2. **Keep Certificates Updated**
   - Use Let's Encrypt for production
   - Set up auto-renewal
   - Monitor expiration dates

## Incident Response

### If You Suspect a Security Breach

1. **Immediate Actions**

   - Rotate all credentials immediately
   - Review access logs
   - Disable compromised accounts
   - Document the incident

2. **Investigation**

   - Check git history for unauthorized commits
   - Review Docker logs: `docker compose logs`
   - Check n8n execution logs
   - Review database access logs

3. **Recovery**
   - Restore from clean backup if needed
   - Update all dependencies
   - Patch vulnerabilities
   - Implement additional monitoring

### Security Monitoring

1. **Set Up Alerts**

   ```bash
   # Monitor failed login attempts
   # Track unusual API usage
   # Alert on configuration changes
   ```

2. **Regular Audits**
   - Review credentials quarterly
   - Check for exposed secrets
   - Update dependencies
   - Review access permissions

## Security Checklist

### Before Committing Code

- [ ] No `.env` files included
- [ ] No API keys or passwords in code
- [ ] No database credentials
- [ ] No private keys or certificates
- [ ] Sensitive data in `.gitignore`
- [ ] Pre-commit hooks pass

### Before Deploying

- [ ] All credentials rotated from defaults
- [ ] TLS/SSL configured
- [ ] Firewall rules in place
- [ ] Authentication enabled
- [ ] Monitoring configured
- [ ] Backups configured
- [ ] Incident response plan ready

### Regular Maintenance

- [ ] Rotate credentials (quarterly)
- [ ] Update dependencies (monthly)
- [ ] Review access logs (weekly)
- [ ] Test backups (monthly)
- [ ] Security audit (quarterly)

## Resources

### Security Tools

- **git-secrets** - Prevent committing secrets
- **gitleaks** - Scan for secrets in git history
- **pre-commit** - Git hook framework
- **Docker Bench Security** - Docker security audit
- **OWASP ZAP** - Web application security testing

### Documentation

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [Docker Security Best Practices](https://docs.docker.com/engine/security/)
- [n8n Security Documentation](https://docs.n8n.io/hosting/security/)
- [Datadog Security](https://docs.datadoghq.com/security/)

## Reporting Security Issues

If you discover a security vulnerability:

1. **DO NOT** open a public issue
2. **DO NOT** commit a fix to a public branch
3. **DO** contact the repository maintainers privately
4. **DO** provide detailed information about the vulnerability

## License

This security documentation is part of the n8n Integration Development & Demo Repository.
