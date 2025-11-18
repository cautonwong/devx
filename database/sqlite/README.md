# SQLite Examples

This directory contains Python examples for interacting with a local SQLite database. SQLite is a file-based database, ideal for local development, testing, or embedded applications.

## Examples

1.  **`01-connect-test.py`**: Connects to a SQLite database file and prints its version.
2.  **`02-schema-init.py`**: Creates a `products` table if it doesn't exist in the SQLite database file.
3.  **`03-crud-operations.py`**: Demonstrates basic Create, Read, Update, Delete operations on the `products` table.

## Getting Started

1.  **Navigate**: `cd database/sqlite`
2.  **Run an Example**:
    -   Connect Test: `python 01-connect-test.py`
    -   Schema Init: `python 02-schema-init.py`
    -   CRUD Operations: `python 03-crud-operations.py`

A `dev.db` file will be created in this directory when you run the examples.
