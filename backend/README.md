# Backend services (per-domain)

Each domain is a small FastAPI service that can run independently. Services:
- `auth` (POST /auth/signup, POST /auth/login, GET /me)
- `accounts` (GET /accounts)
- `transactions` (GET /transactions)
- `imports` (POST /imports/presign)
- `reports` (GET /reports/month-summary)

Run locally via Docker Compose (root `docker-compose.yml`) which exposes:
- auth: 8000
- accounts: 8001
- transactions: 8002
- imports: 8003
- reports: 8004
