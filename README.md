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

| URL | What |
|-----|------|
| http://localhost:8088 | Web client (the API answers under `/api` on the same origin) |
| http://localhost:8025 | Mailpit: password reset emails |
| http://localhost:16686 | Jaeger: traces of the API |

The first user is `admin` (`admin@sale-project.local`) and has no password: use "Forgot your password?" on the
login page, open the email in Mailpit and set up the authenticator app.

## Development

To run the API from an IDE and the web client with `ng serve`, see the README of each submodule.
The API repository has its own `compose.yaml` with PostgreSQL, Mailpit and Jaeger for that.

## Update a submodule

The submodules point to a fixed commit. To take a newer one:

```bash
git -C sale-project-api pull
git add sale-project-api
git commit -m "build: update sale-project-api"
```
