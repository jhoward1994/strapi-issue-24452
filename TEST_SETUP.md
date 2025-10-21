# Test Setup for Strapi Auth Fix (Issue #24452)

## Purpose

This test setup recreates the **previously broken** reverse proxy scenario from
[Strapi issue #24452](https://github.com/strapi/strapi/issues/24452) to verify
that the latest Strapi fixes prevent authentication failures without requiring
workarounds.

## The Original Issue

In Strapi v5.24.0, admin authentication failed in production when:

- Strapi ran behind a reverse proxy (nginx, etc.)
- The proxy didn't forward proper headers (X-Forwarded-Proto)
- Strapi saw the connection as HTTP and refused to send secure cookies
- Error: "Failed to create admin refresh session Cannot send secure cookie over unencrypted connection"

**Previous Workaround**: Add `proxy: { koa: true }` to `config/server.ts`

**This Test**: Verifies that the latest Strapi version works **without** the workaround config.

## Test Setup Architecture

```
Browser (HTTP)
    ↓
nginx:8080 (reverse proxy, NO X-Forwarded-Proto headers)
    ↓
Strapi:1337 (sees connection as HTTP)
```

This is intentionally the "broken" configuration to test that Strapi now handles it correctly.

## Configuration Details

### nginx.conf

- Proxies traffic from port 8080 to Strapi on port 1337
- **Intentionally does NOT forward**:
  - `X-Forwarded-Proto`
  - `X-Forwarded-For`
  - `X-Real-IP`
- This recreates the problematic production scenarios

### config/server.ts

- **Does NOT include** `proxy: { koa: true }` workaround
- Minimal configuration to test the core fix

## Running the Test

### Prerequisites

- Docker and Docker Compose installed
- `.env` file configured (copy from `.env.example` and update values)

### Start the Test Environment

```bash
# Build and start both containers
docker-compose up --build

# Or run in detached mode
docker-compose up --build -d
```

### Access Points

1. **Direct to Strapi** (bypasses proxy):

   - URL: http://localhost:1337/admin
   - This should work normally

2. **Through nginx proxy** (the test scenario):
   - URL: http://localhost:8080/admin
   - This is where issue #24452 would have failed
   - With the fix, authentication should work here too
