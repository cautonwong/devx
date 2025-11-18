# Rust Backend Examples

This directory contains Rust backend examples using the Actix Web framework, demonstrating various functionalities including hot-reloading and database interaction.

## Examples

1.  **`01-basic-server/`**: A simple "Hello World" Actix Web server.
2.  **`02-postgres-api/`**: An Actix Web API that connects to the PostgreSQL database.
3.  **`03-full-api/`**: A more comprehensive API with multiple routes and in-memory data.

## Getting Started

1.  **Navigate**: `cd backend/rust`
2.  **Run an Example**:
    -   For `01-basic-server`: `cargo watch -x "run --bin 01-basic-server"`
    -   For `02-postgres-api`: `cargo watch -x "run --bin 02-postgres-api"`
    -   For `03-full-api`: `cargo watch -x "run --bin 03-full-api"`

Each example uses `cargo watch` for hot-reloading. You might need to install it: `cargo install cargo-watch`.

## Database Configuration

The `02-postgres-api` example connects to the PostgreSQL service defined in `docker-compose.yml`.
-   **Host**: `postgresql` (when running inside the devcontainer)
-   **Port**: `5432`
-   **User**: `devuser`
-   **Password**: `devpassword`
-   **Database**: `devdb`
