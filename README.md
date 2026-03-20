# Arhat — APMC Market Platform

Mobile-first Rails 8 app for Byadgi chilli market operations.

## Tenant Roles

| Role | Login | Sees |
|---|---|---|
| **Commission Agent** | Own farmers, lots, lot items | Full CRUD on farmers + lots |
| **Trader** | Graded lots available for purchase | Read-only lot browser |
| **Cold Storage** | Lots with `stored` status | Read-only storage inventory |

## Architecture

```
global.sqlite3
├── tenants   (commission_agent / trader / cold_storage)
└── sessions  (auth tokens)

storage/tenants/{slug}.sqlite3   ← per tenant (activerecord-tenanted)
├── farmers
├── lots
└── lot_items
```

Each commission agent gets a **completely isolated SQLite database**.
Traders and cold storage tenants share the default commission agent's DB
context — in production you'd route them via subdomain to the correct tenant.

## Setup

```bash
bundle install

# Create storage directories
mkdir -p storage/tenants

# Global DB — tenants + sessions
rails db:create
rails db:migrate:global   # if using separate migration path
# OR for simple setup:
rails db:migrate

# Seed sample data
rails db:seed
```

## Run

```bash
rails server
# Visit http://localhost:3000
```

## Sample Logins (after seed)

| Role | Email | Password |
|---|---|---|
| Commission Agent | btp@arhat.local | password123 |
| Trader | svk@arhat.local | password123 |
| Cold Storage | nda@arhat.local | password123 |

## Data Model

```
Tenant (global)           — name, slug, role, email, phone, password_digest
Session (global)          — tenant_id, token

Farmer (per-tenant)       — name, phone, village, taluk, district,
                            aadhaar_last4, bank_account, ifsc
  └── Lot                 — lot_number, arrival_date, status, vehicle_number,
                            driver_name, source_market, advance_paid
        └── LotItem       — variety (KDL/DABBI/TEJA/5531/LAALI/DB/RUDRA/2043),
                            grade (FAQ/A/B/C/REJECT), bags, weight_kg, rate_per_kg
```

## Lot Status Flow

```
arrived → weighed → graded → sold
                           → stored
```

## Varieties Supported

KDL · DABBI · TEJA · 5531 · LAALI · DB · RUDRA · 2043 · OTHER

## Tenant Isolation

Uses [activerecord-tenanted](https://github.com/basecamp/activerecord-tenanted).
Each commission agent slug maps to `storage/tenants/{slug}.sqlite3`.
The middleware `TenantResolver` sets the current tenant from `session[:tenant_slug]` on every request.
