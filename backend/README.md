# Multi-Language Backend Boilerplate

Welcome to the Backend Boilerplate!

This directory is a powerful starting point for building modern web services and APIs. It's designed to let you experiment and develop with several popular backend languages, all within the same unified environment.

## Core Philosophy

-   **Polyglot by Design**: Why choose one language when you can use the best tool for the job? We provide parallel examples in Go, Node.js, Python, and Rust.
-   **Developer Experience First**: Each language is set up with **hot-reloading**, meaning the server automatically restarts when you save a file, giving you a fast and efficient development loop.
-   **Integrated Services**: The examples are pre-configured to connect to the PostgreSQL and MongoDB database services that are automatically started by our Docker environment.

## Available Languages

Click into a directory to see specific examples for that language:

-   `go/`: Examples using Go's robust standard library (`net/http`) and the popular `pgx` driver for PostgreSQL.
-   `nodejs/`: Examples using the ubiquitous Express.js framework.
-   `python/`: Examples using the modern and fast FastAPI framework.
-   `rust/`: Examples using the safe and performant Actix Web framework.

## How the Database Services Work

When you launched the devcontainer, `docker-compose.yml` automatically started two database services in the background:

-   **PostgreSQL**: A powerful, open-source relational database.
-   **MongoDB**: A popular, flexible NoSQL document database.

These are running in their own Docker containers but are accessible from your main `devcontainer` and from your local machine.

**Connection Details:**
-   **PostgreSQL**:
    -   **Host**: `postgresql` (this is the service name, accessible from inside the devcontainer)
    -   **Port**: `5432`
    -   **User**: `devuser`
    -   **Password**: `devpassword`
    -   **Database Name**: `devdb`
-   **MongoDB**:
    -   **Host**: `mongodb`
    -   **Port**: `27017`
    -   **User**: `devuser`
    -   **Password**: `devpassword`
    -   **Database Name**: `admin` (for authentication)

## Getting Started: A "Dummy-Proof" Guide

Let's run a Python example. The steps are very similar for all other languages.

1.  **Make sure you are in the devcontainer.** All commands are run from the VS Code terminal.

2.  **Navigate to the Python directory:**
    ```sh
    cd backend/python
    ```

3.  **Install the dependencies:** Each language has its own dependency file. For Python, it's `requirements.txt`.
    ```sh
    pip install -r requirements.txt
    ```
    *(For Node.js, you would run `npm install`. For Go and Rust, the dependencies are handled when you build/run).*

4.  **Run the server with hot-reloading:** We'll run the second example, which connects to PostgreSQL.
    ```sh
    uvicorn 02-postgres-api.main:app --reload --port 3004
    ```

5.  **See the output:** The terminal will show something like this:
    ```
    INFO:     Uvicorn running on http://0.0.0.0:3004 (Press CTRL+C to quit)
    INFO:     Started reloader process [12345]
    INFO:     Database schema initialized.
    ```

6.  **Test the API:** You can now access this server.
    -   From inside the devcontainer, you can use `curl`:
        ```sh
        curl http://localhost:3004/
        ```
    -   From your local machine's web browser, you can also navigate to `http://localhost:3004`. VS Code automatically forwards the ports for you!

7.  **Make a change!** Open `backend/python/02-postgres-api/main.py`. Change the message in the `read_root` function from `"Hello from Python PostgreSQL API!"` to `"Hello devx!"`. Save the file. You will see the server automatically restart in the terminal. Refresh your browser to see the change instantly.

Now you can explore the other languages and examples! Each has its own `README.md` with the specific commands to run.
