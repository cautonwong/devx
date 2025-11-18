# Node.js Backend Examples

This directory contains Node.js backend examples using Express.js, demonstrating various functionalities including hot-reloading and database interaction.

## Examples

1.  **`01-basic-server/`**: A simple "Hello World" Express.js server.
2.  **`02-postgres-api/`**: An Express.js API that connects to the PostgreSQL database.
3.  **`03-full-api/`**: A more comprehensive API with multiple routes and potentially more complex logic.

## Getting Started

1.  **Navigate**: `cd backend/nodejs`
2.  **Install Dependencies**: `npm install`
3.  **Run an Example**:
    -   For `01-basic-server`: `npm run dev-01`
    -   For `02-postgres-api`: `npm run dev-02`
    -   For `03-full-api`: `npm run dev-03`

Each example uses `nodemon` for hot-reloading.

## Database Configuration

The `02-postgres-api` example connects to the PostgreSQL service defined in `docker-compose.yml`.
-   **Host**: `postgresql` (when running inside the devcontainer)
-   **Port**: `5432`
-   **User**: `devuser`
-   **Password**: `devpassword`
-   **Database**: `devdb`
