# MongoDB Examples

This directory contains Python examples for interacting with the MongoDB service provided by `docker-compose.yml`.

## Examples

1.  **`01-connect-test.py`**: Connects to the database and prints its version.
2.  **`02-collection-init.py`**: Ensures a `products` collection exists and is empty.
3.  **`03-crud-operations.py`**: Demonstrates basic Create, Read, Update, Delete operations on the `products` collection.

## Getting Started

1.  **Navigate**: `cd database/mongodb`
2.  **Install Dependencies**: `pip install -r requirements.txt`
3.  **Run an Example**:
    -   Connect Test: `python 01-connect-test.py`
    -   Collection Init: `python 02-collection-init.py`
    -   CRUD Operations: `python 03-crud-operations.py`

## Database Configuration

-   **Host**: `mongodb` (when running inside the devcontainer)
-   **Port**: `27017`
-   **User**: `devuser`
-   **Password**: `devpassword`
-   **Database**: `devdb`
