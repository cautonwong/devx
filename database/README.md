# Database Boilerplate

Welcome to the Database Boilerplate!

This directory contains a collection of simple, executable scripts designed to help you get started with different kinds of databases. It's the perfect place to learn and experiment with database connections, schemas, and queries.

## Core Philosophy

-   **Hands-On Learning**: Instead of just reading, you can run simple Python scripts to see how to connect, create, read, update, and delete data.
-   **Service-Oriented**: The examples are designed to connect to the managed database services (`PostgreSQL` and `MongoDB`) that are automatically started by our Docker environment.
-   **Variety**: We provide examples for a relational database (PostgreSQL), a NoSQL document database (MongoDB), and a simple file-based database (SQLite).

## The Databases

### PostgreSQL (Relational Database)

-   **What it is**: A powerful, open-source object-relational database system with over 30 years of active development that has earned it a strong reputation for reliability, feature robustness, and performance.
-   **Examples**: See the `postgresql/` directory.
-   **Service Details**:
    -   **Host**: `postgresql` (the service name inside the container network)
    -   **Port**: `5432`
    -   **User**: `devuser`
    -   **Password**: `devpassword`
    -   **Database Name**: `devdb`

### MongoDB (NoSQL Database)

-   **What it is**: A source-available cross-platform document-oriented database program. Classified as a NoSQL database program, MongoDB uses JSON-like documents with optional schemas.
-   **Examples**: See the `mongodb/` directory.
-   **Service Details**:
    -   **Host**: `mongodb`
    -   **Port**: `27017`
    -   **User**: `devuser`
    -   **Password**: `devpassword`
    -   **Database Name**: `admin` (for authentication)

### SQLite (File-based Database)

-   **What it is**: A C-language library that implements a small, fast, self-contained, high-reliability, full-featured, SQL database engine. It's incredibly useful for local development, testing, or in applications that need a simple, embedded database.
-   **Examples**: See the `sqlite/` directory.
-   **Service Details**: No service needed! SQLite runs directly as a file (`dev.db`) within its directory.

## Getting Started: A "Dummy-Proof" Guide

Let's run the PostgreSQL examples.

1.  **Make sure you are in the devcontainer.** The database services are running in the background.

2.  **Navigate to the PostgreSQL directory:**
    ```sh
    cd database/postgresql
    ```

3.  **Install the dependencies:** The Python scripts need a "driver" to talk to PostgreSQL.
    ```sh
    pip install -r requirements.txt
    ```

4.  **Run the "Connection Test" example:** This script simply connects to the database and prints its version to confirm everything is working.
    ```sh
    python 01-connect-test.py
    ```
    **Expected Output:**
    ```
    Successfully connected to PostgreSQL! Version: PostgreSQL 13.x ...
    ```

5.  **Run the "Schema Initializer" example:** This script creates a table named `products`.
    ```sh
    python 02-schema-init.py
    ```
    **Expected Output:**
    ```
    Table 'products' created or already exists.
    ```

6.  **Run the "CRUD" example:** This script demonstrates the full Create, Read, Update, and Delete lifecycle.
    ```sh
    python 03-crud-operations.py
    ```
    **Expected Output:** You will see a series of print statements showing products being created, listed, updated, and deleted.

You can now explore the `mongodb/` and `sqlite/` directories to see how they differ!
