# BOOKSY — Event Seat Holds & Bookings

A self-contained full-stack web application for event seat reservations with strict database-level concurrency, automatic TTL expiry, idempotent booking confirmation, and server-side ownership enforcement.

## Architecture

- **Backend**: C# HTTP/1.1 server (`server/*.cs`) compiled directly with Windows `.NET Framework 4.8` (`csc.exe`) — zero external packages or Node/Python runtimes required.
- **Database**: Native **SQLite 3** (`winsqlite3.dll`, WAL mode, `PRAGMA foreign_keys = ON`, `PRAGMA busy_timeout = 10000`).
- **Frontend**: Vanilla HTML5, CSS, and ES2020+ JavaScript (`public/index.html`, `public/styles.css`, `public/app.js`).

## Hard-Gate Guarantees (G1–G4)

- **G1 — Zero Oversell Under Concurrency**:
  - `events.available_seats` has a database `CHECK (available_seats >= 0 AND available_seats <= capacity)` constraint.
  - Seat holds execute inside `BEGIN IMMEDIATE` transactions with an atomic conditional update:
    `UPDATE events SET available_seats = available_seats - ?1 WHERE id = ?2 AND available_seats >= ?1;`
    followed by checking `sqlite3_changes(db) == 1`.
- **G2 — Automatic Hold TTL Expiration**:
  - Each hold records `expires_at` (default 120 seconds, configurable per event).
  - A background sweeper runs every 1 second to mark lapsed holds `EXPIRED` and atomically return their seats to `events.available_seats`.
  - All read/write endpoints also run `ExpireLapsedHoldsInTx` inside `BEGIN IMMEDIATE` before inspecting availability or confirming holds.
- **G3 — Idempotent Confirm**:
  - `POST /api/holds/:id/confirm` requires an `Idempotency-Key` header (or `idempotencyKey` body field).
  - Backed by `PRIMARY KEY (user_id, idempotency_key)` in `idempotency_records` and a unique index on `reservations(user_id, confirm_idempotency_key)`.
  - Retries (sequential or concurrent) return the exact same booking and `booking_code` without creating a second booking or double-charging seats.
- **G4 — Server-Side Ownership Enforcement**:
  - Every confirm and cancel endpoint resolves the authenticated user from the `HttpOnly` session cookie or `Bearer` token on the server.
  - Verifies `reservation.user_id == currentUser.id` (`403 Forbidden` otherwise) and includes `AND user_id = ?` in the SQL `UPDATE`.

## Running the Website

```powershell
powershell -ExecutionPolicy Bypass -File .\start.ps1
```

Then open `http://127.0.0.1:8080/` in your browser.

## Running Automated Gate Tests

```powershell
powershell -ExecutionPolicy Bypass -File .\test.ps1
```
