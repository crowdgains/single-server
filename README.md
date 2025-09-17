# CrowdGains Single-Server Deployment

This repository contains deployment configurations for running CrowdGains on a single server using Docker Compose.

## Quick Start

This repository is automatically used by the CrowdGains installer. You typically don't need to clone this manually.

```bash
curl -fsSL https://install.crowdgains.com | sudo bash
```

## Manual Installation

If you prefer to install manually:

1. **Clone this repository:**
   ```bash
   git clone https://github.com/crowdgains/single-server.git
   cd single-server
   ```

2. **Copy and configure environment:**
   ```bash
   cp env.example .env
   # Edit .env with your configuration
   ```

3. **Start services:**
   ```bash
   docker compose up -d
   ```

## What's Included

- **Docker Compose Configuration** (`docker-compose.yml`)
  - CrowdGains application container
  - PostgreSQL database
  - Automatic health checks
  - Volume persistence

- **Environment Template** (`env.example`)
  - All required environment variables
  - Secure defaults
  - Documentation for each setting

## Requirements

- Linux server (Ubuntu 20.04+ recommended)
- Docker and Docker Compose
- 2GB+ RAM
- 10GB+ disk space
- Internet connectivity

## Architecture

This single-server deployment is designed for:
- Small to medium businesses
- Development and testing
- Single-tenant installations
- Up to moderate traffic loads

For high-availability or multi-tenant deployments, see [crowdgains/multi-server](https://github.com/crowdgains/multi-server).

## Configuration

Key environment variables in `.env`:

- `COMPANY_NAME` - Your company name
- `ADMIN_EMAIL` - Administrator email
- `ADMIN_PASSWORD` - Administrator password
- `POSTGRES_PASSWORD` - Database password
- `JWT_SECRET` - JWT signing secret

## Support

- [Documentation](https://docs.crowdgains.com)
- [Community Support](https://community.crowdgains.com)
- [Enterprise Support](https://crowdgains.com/support)

## License

CrowdGains is proprietary software. This deployment configuration is provided under the MIT License.