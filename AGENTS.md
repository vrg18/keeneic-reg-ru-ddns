# AGENTS.md - Project History

This document tracks significant changes and improvements made to the keeneic-reg-ru-ddns project.

## Overview

This project provides a dynamic DNS (DDNS) updater for Reg.ru domain hosting, designed to run on Keenetic routers with Entware. It automatically updates DNS A records when the public IP address changes.

## Initial Release (2025-11-13)

**Commit:** `0bcc3e8` - First commit  
**Author:** v.grigoryev  
**Date:** 2025-11-13 11:00:41 +0300

### Features Implemented

#### Core Functionality
- **Dynamic DNS Update Script** (`reg-ru-ddns.sh`)
  - Automatic public IP detection using multiple fallback providers (ipify.org, ifconfig.me, checkip.amazonaws.com)
  - Integration with Reg.ru API for DNS zone management
  - Smart IP change detection - only updates when IP actually changes
  - Support for multiple subdomains via comma-separated list
  - State persistence to avoid unnecessary API calls

#### API Integration
- **Reg.ru API Methods Used:**
  - `zone/clear` - Clears existing DNS zone records
  - `zone/add_alias` - Adds A record aliases for each subdomain

#### Notification System
- Telegram bot integration for real-time notifications:
  - Alerts on IP change success
  - Error notifications for API failures
  - IP detection failures

#### Error Handling
- Comprehensive validation of required environment variables
- Graceful fallback for IP detection services
- JSON response parsing and error reporting
- Exit codes for monitoring integration

#### Configuration
- Environment variable-based configuration (`reg-ru-ddns.env`)
- Required variables: `USERNAME`, `PASSWORD`, `DOMAIN`, `SUBDOMAINS`
- Optional variables: `TTL` (default: 300), `TOKEN`, `CHAT_ID`

### Deployment Features

#### Cron Integration
- Automated 5-minute interval checks via crontab
- Log rotation and output redirection
- Service management through Entware's S10cron init script

#### Installation Documentation
- Complete setup instructions in README.md
- File placement and permissions configuration
- Cron setup and verification steps
- Log monitoring and troubleshooting commands

### Technical Highlights
- POSIX-compliant shell script for broad compatibility
- Minimal dependencies (curl, jq)
- Stateful operation with last-known IP tracking
- Secure credential handling via environment files

---

*Last Updated: 2025-11-13*
