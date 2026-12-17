# Mobile Shop POS & Repair Management

Offline-first POS for a mobile accessories and repair shop. One laptop runs the server and holds the only database; phones and other PCs use it over the shop Wi-Fi. No cloud database, no cloud API.

## Architecture

```
 Phones / PCs (browser or installed PWA)
        │  shop Wi-Fi (LAN only)
        ▼
 Shop laptop ── FastAPI ── SQLAlchemy ── SQLite (backend/data/shop.db)  ◄── single source of truth
        │
        └── serves the built React app at http://<laptop-ip>:8000   (Local Shop Mode)
```

- **Backend** `backend/app`: `models/` (16 tables), `schemas/`, `routers/`, `services/`, `security.py` (Argon2 + JWT), Alembic migrations.
- **Money** is stored as integer paisa. **Timestamps** are stored in UTC and shown in Asia/Karachi. **Dates** display as DD-MM-YYYY.
- **Frontend** `frontend/src`: React, Vite, Tailwind v4, React Router, TanStack Query, React Hook Form + Zod. System fonts only, so nothing needs internet.
- The UI shows success only after the server confirms a commit. If the server is unreachable it says so.

## Run on Windows (shop laptop)

Needs Python 3.11+ and Node.js 20+ (LTS).

1. Double-click `setup.bat` once. It installs everything, builds the app, creates the database and asks you to choose the administrator password.
2. Double-click `start.bat`. It prints the laptop's IPv4 address.
3. On the laptop open `http://localhost:8000`. On a phone on the same Wi-Fi open `http://<that IPv4>:8000`.
4. Backup: `backup.bat` (safe while running). Files land in `backend/backups/`.
5. Restore: stop the server, copy a file from `backend/backups/` over `backend/data/shop.db`, delete `shop.db-wal` and `shop.db-shm` if present, start again.

If phones cannot connect, allow Python through Windows Firewall for **Private** networks and give the laptop a fixed IP in your router.

## Run for development

```bash
cd backend && python -m venv .venv && .venv/bin/pip install -r requirements-dev.txt
.venv/bin/python -m app.cli create-admin
.venv/bin/uvicorn app.main:app --reload          # API on :8000
cd ../frontend && npm install && npm run dev      # UI on :5173, /api proxied to :8000
```

Tests: `cd backend && pytest` and `cd frontend && npm test`.

## Netlify mode

Netlify hosts only the static frontend. It cannot run FastAPI or SQLite, and the `backend/`, `.bat` and `scripts/` folders must never be published.

**Deploy from Git (recommended).** Push the whole project to GitHub. In Netlify: Add new site, Import from Git, pick the repo. `netlify.toml` sets everything (base `frontend`, command `npm run build`, publish `dist`, SPA redirect), so leave Netlify's build fields as detected.

**Deploy by drag-and-drop.** Run `cd frontend && npm install && npm run build`, then drag **only** the `frontend/dist` folder onto Netlify's Deploys page. Never drag the project root.

Connecting the hosted app to the shop: on the Sign-in screen use **Server address**. Add the Netlify URL to `CORS_ORIGINS` in `backend/.env` and restart. Browsers block an **HTTPS** page (Netlify) from calling an **HTTP** LAN address (`http://192.168.x.x:8000`) as mixed content, and the app warns about this. Reliable options: open the app from the laptop (Local Shop Mode), or give the laptop an HTTPS address that each phone trusts (Phase 7).

## Status

| Phase | Scope | State |
|---|---|---|
| 1 | Setup, 16-table schema, migration, auth, roles, dashboard | **Done, tested** |
| 2 | Categories, products, suppliers, inventory, stock movements | Next |
| 3 | POS checkout, payments, history, void, returns | Pending |
| 4 | Repairs and spare parts | Pending |
| 5 | Customers, purchases, expenses | Pending |
| 6 | Reports, financial calculations, audit views | Pending |
| 7 | PWA, offline shell caching, LAN HTTPS, mobile polish | Pending |
| 8 | Hardening, scheduled backups, restore UI, Netlify deployment | Pending |

Phase 1 delivers: all models with FK/CHECK/unique constraints, initial migration, Argon2 login, logout, change password, active/inactive users, admin/staff roles, login throttling, audit log on auth and user changes, health endpoint, real-data dashboard with date filters, connection indicator, collapsible sidebar and mobile bottom nav.
