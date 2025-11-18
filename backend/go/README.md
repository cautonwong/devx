# Go Backend Examples

This directory contains Go backend examples using the standard `net/http` package, demonstrating various functionalities including hot-reloading and database interaction.

## Examples

1.  **`01-basic-server/`**: A simple "Hello World" HTTP server.
2.  **`02-postgres-api/`**: An HTTP API that connects to the PostgreSQL database.
3.  **`03-full-api/`**: A more comprehensive API with multiple routes and in-memory data.

## Getting Started

1.  **Navigate**: `cd backend/go`
2.  **Initialize Go Modules**: `go mod tidy` (run once per example directory)
3.  **Run an Example**:
    -   For `01-basic-server`: `go run 01-basic-server/main.go` (no hot-reload) or `air -c 01-basic-server/.air.toml` (with hot-reload)
    -   For `02-postgres-api`: `go run 02-postgres-api/main.go` (no hot-reload) or `air -c 02-postgres-api/.air.toml` (with hot-reload)
    -   For `03-full-api`: `go run 03-full-api/main.go` (no hot-reload) or `air -c 03-full-api/.air.toml` (with hot-reload)

For hot-reloading, you need to install `air`: `go install github.com/cosmtrek/air@latest`.

## Database Configuration

The `02-postgres-api` example connects to the PostgreSQL service defined in `docker-compose.yml`.
-   **Host**: `postgresql` (when running inside the devcontainer)
-   **Port**: `5432`
-   **User**: `devuser`
-   **Password**: `devpassword`
-   **Database**: `devdb`
