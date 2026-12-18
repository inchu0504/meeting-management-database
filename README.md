# Meeting Management Database

A PostgreSQL database starter for a Meeting Management System, designed for a NestJS backend.

## Features represented

- Users and organization membership
- Meeting creation, scheduling and status
- Recurring meeting configuration
- Registered participants and guest participants
- Invitations and invitation responses
- Waiting-room admission workflow
- Cloud recording metadata and consent flag
- Transcript storage
- In-meeting messages and shared-file metadata

## Requirements

- PostgreSQL 14 or later
- pgAdmin or `psql`
- Node.js/NestJS for the application layer (not required to create the database)

## Create the database

```sql
CREATE DATABASE meeting_management;
```

Connect to `meeting_management`, then run:

```bash
psql -U postgres -d meeting_management -f schema.sql
psql -U postgres -d meeting_management -f seed.sql
```

Alternatively, open `schema.sql` and `seed.sql` in pgAdmin's Query Tool and execute them in that order.

## Environment variables for a future NestJS API

Copy `.env.example` to `.env` and fill in your local credentials. Never commit `.env`.

## Suggested first API endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| POST | `/meetings` | Create a meeting |
| GET | `/meetings` | List meetings for the authenticated user |
| GET | `/meetings/:id` | Get meeting details |
| PATCH | `/meetings/:id` | Update meeting details |
| DELETE | `/meetings/:id` | Cancel/delete a meeting |
| POST | `/meetings/:id/participants` | Add a participant |
| GET | `/meetings/:id/participants` | List participants |
| POST | `/meetings/:id/invitations` | Create an invitation |
| POST | `/meetings/:id/waiting-room/:participantId/admit` | Admit a participant |
| GET | `/meetings/:id/messages` | List meeting chat messages |

## Important design notes

- `meetings.meeting_code` is the shareable meeting identifier. Do not expose sequential database IDs as public meeting codes.
- Store password hashes, never plaintext passwords. The demo users intentionally have no password hash.
- `passcode_hash` should contain a securely hashed passcode, not the raw passcode.
- `meeting_recordings.storage_key` stores an object-storage key (for example, an S3 key), not the recording binary.
- `meeting_messages` supports meeting chat. Persistent team chat/channels can be added as a separate module.
- Use transactions when creating a meeting together with its recurrence, participants and invitations.
- The schema is a practical starter and does not implement the entire video platform CRD. Billing, webinars, polls, breakout rooms, notifications, audit logs, and media signaling are intentionally outside this first database version.

## Suggested Git workflow

```bash
git init
git add .
git commit -m "Add meeting management PostgreSQL schema"
git branch -M main
git remote add origin <your-github-repository-url>
git push -u origin main
```

## Testing with a teammate

Share the GitHub repository and have your teammate create the same database locally using `schema.sql` and `seed.sql`. For API testing, each person should run their own local PostgreSQL instance and backend. Do not publish database passwords or expose PostgreSQL directly to the internet. If you need to test against a shared database, use a secured, temporary test environment with a dedicated least-privilege database user.
