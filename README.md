# Sale Project

Runs the whole system with Docker: the Angular web client behind nginx, the Spring Boot API, PostgreSQL,
Mailpit (fake SMTP) and Jaeger (traces).

| Folder | Repository |
|--------|------------|
| `sale-project-api` | Spring Boot modulith (submodule) |
| `sale-project-web` | Angular client (submodule) |

## Run

```bash
git clone --recurse-submodules https://github.com/RuddyQuispe/sale-project-modulith.git
cd sale-project-modulith
cp .env.example .env          # then fill every value
scripts/build-images.sh
docker compose up -d
```

`scripts/build-images.sh` builds the images from the source code in the local folders, as it is now: whatever
branch is checked out, uncommitted changes included. It needs only Docker. Each image is tagged `latest` and with
its commit (plus `-dirty` when it has uncommitted changes). To build only one: `scripts/build-images.sh sale-project-api`.

| URL | What |
|-----|------|
| http://localhost:8088 | Web client (the API answers under `/api` on the same origin) |
| http://localhost:8025 | Mailpit: password reset emails |
| http://localhost:16686 | Jaeger: traces of the web client and the API (see [Tracing](#tracing)) |

The first user is `admin` (`admin@sale-project.local`) and has no password: use "Forgot your password?" on the
login page, open the email in Mailpit and set up the authenticator app.

## Tracing

Every request is traced from the browser to the SQL queries, through the modules of the API and the events
between them. The browser starts the trace and sends it in the `traceparent` header. Each span carries the
`session.id` of the login (kept when the token is refreshed) and the `user.id`. A request is one trace and a session
is many traces, so searching Jaeger by the `session.id` attribute lists everything a user did in that session.

![Tracing from the browser to the database](docs/tracing-diagram.png)

[Demo video](docs/tracing-demo.mp4): a user logs in, creates a product, adds stock and registers an order; then
Jaeger lists the traces of that session and opens the order trace, with the `ReduceStock` and `StockReduced` events.

Request and response bodies, SQL parameter values and tokens are never recorded in traces.

## Development

To run the API from an IDE and the web client with `ng serve`, see the README of each submodule.
The API repository has its own `compose.yaml` with PostgreSQL, Mailpit and Jaeger for that.

## Update a submodule

The submodules point to a fixed commit; it only matters when cloning, because the images are built from whatever
the folders hold. To record a newer one:

```bash
git -C sale-project-api pull
git add sale-project-api
git commit -m "build: update sale-project-api"
```
