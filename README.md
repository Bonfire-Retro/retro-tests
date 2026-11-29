# E2E Tests

Playwright end-to-end tests for the Retro app, covering both API endpoints and browser-based UI flows.

## Prerequisites

- Node.js 22+
- pnpm, via Corepack: run `corepack enable` once and the version pinned in `package.json` is used
- Docker & Docker Compose (for the full stack)
- A built Retro API Docker image (see [Building the API image](#building-the-api-image))

## Setup

```bash
pnpm install
pnpm exec playwright install chromium
```

## Running the Stack

The tests require a running stack (API, UI, Keycloak, PostgreSQL, RabbitMQ):

```bash
# JVM image
RETRO_API_IMAGE=retro-api:jvm docker compose up -d

# Native image
RETRO_API_IMAGE=retro-api:native docker compose up -d
```

A global setup script waits up to 60 seconds for the API health endpoint before tests begin.

### Building the API Image

From the `retro-api/` directory:

```bash
./gradlew bootBuildImage --imageName=retro-api:jvm        # JVM
./gradlew bootBuildImage -PbuildNative --imageName=retro-api:native  # Native
```

## Running Tests

```bash
pnpm test              # All tests
pnpm run test:api      # API tests only
pnpm run test:ui       # UI tests only
pnpm run report        # Open the HTML test report
```

Or with Playwright directly:

```bash
pnpm exec playwright test
pnpm exec playwright test tests/api/
pnpm exec playwright test tests/ui/
pnpm exec playwright test tests/api/teams.spec.ts   # Single file
```

## Test Structure

```
tests/
├── global-setup.ts          # Waits for API health check
├── helpers/
│   ├── api.ts               # REST client utilities (createTeam, createRetro, etc.)
│   └── auth/
│       ├── index.ts          # Auth provider factory
│       ├── types.ts          # TestUser, AuthProvider interfaces
│       ├── keycloak.ts       # Keycloak token & user provisioning
│       └── oidc.ts           # Generic OIDC provider support
├── api/
│   ├── auth.spec.ts          # Authentication & 401 handling
│   ├── teams.spec.ts         # Team CRUD
│   ├── retros.spec.ts        # Retro CRUD
│   ├── action-items.spec.ts  # Action item create & complete
│   ├── thoughts.spec.ts      # Thought submission & voting
│   └── share-tokens.spec.ts  # Share token generation & access
└── ui/
    ├── login.spec.ts          # Login flow & auth redirect
    ├── retro-flow.spec.ts     # Full retro workflow (create → add thoughts)
    ├── action-items.spec.ts   # Action item UI creation
    ├── sharing.spec.ts        # Anonymous share link access
    ├── team-management.spec.ts# Team creation from UI
    └── realtime.spec.ts       # Multi-user WebSocket sync
```

## Configuration

Environment variables are defined in `.env` and can be overridden:

| Variable | Default | Description |
|---|---|---|
| `API_BASE_URL` | `http://localhost:8080` | Retro API base URL |
| `UI_BASE_URL` | `http://localhost:3000` | Retro UI base URL |
| `AUTH_PROVIDER` | `keycloak` | Auth provider (`keycloak` or `oidc`) |
| `AUTH_BASE_URL` | `http://localhost:8010` | Auth server URL |
| `AUTH_REALM` | `myrealm` | Keycloak realm name |
| `AUTH_CLIENT_ID` | `retroquest-web` | OIDC client ID |
| `AUTH_ADMIN_USER` | `admin` | Keycloak admin username |
| `AUTH_ADMIN_PASSWORD` | `admin` | Keycloak admin password |

## Docker Compose Services

| Service | Image | Port |
|---|---|---|
| **db** | PostgreSQL 16 | 5432 |
| **auth-server** | Keycloak | 8010 |
| **rabbitmq** | RabbitMQ + STOMP | 61613 |
| **api** | Retro API (`RETRO_API_IMAGE`) | 8080 |
| **ui** | Retro UI (`RETRO_UI_IMAGE`) | 3000 |

## Teardown

```bash
docker compose down
```
