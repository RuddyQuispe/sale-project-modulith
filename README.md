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

`scripts/build-images.sh` builds the images from the main branch of each repository on GitHub (`master` for the
API, `main` for the web client), not from the local folders, so it always takes the latest merged code. The
repositories are private: log in once with `gh auth login` (or set `GIT_AUTH_TOKEN`). Each image is tagged with
the commit it was built from, plus `latest`. To build only one: `scripts/build-images.sh sale-project-api`.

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

The submodules are only a way to clone everything together for development; the images do not use them. They
point to a fixed commit. To take a newer one:

```bash
git -C sale-project-api pull
git add sale-project-api
git commit -m "build: update sale-project-api"
```
