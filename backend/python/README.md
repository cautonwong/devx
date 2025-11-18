# Python Backend Examples

This directory contains Python backend examples using FastAPI, demonstrating various functionalities including hot-reloading and database interaction.

## Examples

1.  **`01-basic-server/`**: A simple "Hello World" FastAPI server.
2.  **`02-postgres-api/`**: A FastAPI that connects to the PostgreSQL database.
3.  **`03-full-api/`**: A more comprehensive API with multiple routes and potentially more complex logic.

## Getting Started

1.  **Navigate**: `cd backend/python`
2.  **Install Dependencies**: `pip install -r requirements.txt`
3.  **Run an Example**:
    -   For `01-basic-server`: `uvicorn 01-basic-server.main:app --reload --port 3003`
    -   For `02-postgres-api`: `uvicorn 02-postgres-api.main:app --reload --port 3004`
    -   For `03-full-api`: `uvicorn 03-full-api.main:app --reload --port 3005`

Each example uses `uvicorn` with `--reload` for hot-reloading.

## Testing

This boilerplate uses `pytest` for testing the FastAPI applications.

1.  **Navigate**: `cd backend/python`
2.  **Install Dependencies**: Make sure you have run `pip install -r requirements.txt` which includes `pytest` and `httpx`.
3.  **Run Tests**:
    ```sh
    pytest
    ```
    This command will automatically discover and run any file named `test_*.py`.

## Database Configuration

The `02-postgres-api` example connects to the PostgreSQL service defined in `docker-compose.yml`.
-   **Host**: `postgresql` (when running inside the devcontainer)
-   **Port**: `5432`
-   **User**: `devuser`
-   **Password**: `devpassword`
-   **Database**: `devdb`
