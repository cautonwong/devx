# PostgreSQL Examples

This directory contains Python examples for interacting with the PostgreSQL database service provided by `docker-compose.yml`.

## Examples

1.  **`01-connect-test.py`**: Connects to the database and prints its version.
2.  **`02-schema-init.py`**: Creates a `products` table if it doesn't exist.
3.  **`03-crud-operations.py`**: Demonstrates basic Create, Read, Update, Delete operations on the `products` table.

## Getting Started

1.  **Navigate**: `cd database/postgresql`
2.  **Install Dependencies**: `pip install -r requirements.txt`
3.  **Run an Example**:
    -   Connect Test: `python 01-connect-test.py`
    -   Schema Init: `python 02-schema-init.py`
    -   CRUD Operations: `python 03-crud-operations.py`

## Database Configuration

-   **Host**: `postgresql` (when running inside the devcontainer)
-   **Port**: `5432`
-   **User**: `devuser`
-   **Password**: `devpassword`
-   **Database**: `devdb`
