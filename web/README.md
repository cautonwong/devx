# Frontend Boilerplate (React + Vite)

Welcome to the Frontend Boilerplate!

This directory provides a modern, fast, and efficient environment for building user interfaces. It's built on two key technologies:

-   **React**: The world's most popular library for building component-based user interfaces.
-   **Vite**: A next-generation frontend tooling that provides an extremely fast development server with hot-module replacement (HMR) for an instant feedback loop.

## Core Philosophy

-   **Fast Development**: Vite's development server starts instantly and reflects your code changes in the browser immediately.
-   **Modern Tooling**: Uses TypeScript for type safety and a modern build setup.
-   **Backend Integration**: The example application is pre-configured to communicate with the backend services provided in the `../backend` directory.

## The Example Application: A Product Catalog

The included `react-app` is a simple application that fetches a list of products from one of the backend services and displays them. This demonstrates a fundamental pattern in web development: a frontend application consuming a backend API.

## Getting Started: A "Dummy-Proof" Guide

This guide assumes you are already running inside the devcontainer environment.

### Step 1: Start a Backend Service

The frontend needs a backend to talk to. Let's start one of the backend examples.

1.  **Open a new terminal** in VS Code (`Terminal` > `New Terminal`). You will now have two terminals.
2.  In the **new terminal**, start one of the backend APIs. We'll use the Node.js "full API" example:
    ```sh
    # In terminal 2
    cd backend/nodejs
    npm install
    npm run dev-03
    ```
    You should see the Node.js server start on port `3002`. Leave this terminal running.

### Step 2: Start the Frontend Application

1.  Go back to your **first terminal**.
2.  Navigate to the React app directory:
    ```sh
    # In terminal 1
    cd frontend/react-app
    ```
3.  Install the dependencies:
    ```sh
    npm install
    ```
4.  **Run the development server:**
    ```sh
    npm run dev
    ```

5.  **See the output:** The terminal will show something like this:
    ```
      VITE v4.4.5  ready in 688 ms

      ➜  Local:   http://localhost:5173/
      ➜  Network: http://172.19.0.3:5173/
      ➜  press h to show help
    ```

6.  **Open the application:** `Ctrl+Click` the `http://localhost:5173/` link in your terminal. VS Code will automatically open this address in your local web browser.

**What to Expect:**
You should see a simple web page with the title "Product Catalog" and a list of products ("Laptop", "Mouse", "Keyboard") fetched from the Node.js backend service you started in Step 1.

### How Backend Communication Works

If you look at `frontend/react-app/src/App.tsx`, you'll see it tries to fetch data from `http://localhost:3002/products`. Because both the backend and frontend are running inside the same devcontainer network, they can communicate with each other directly via `localhost`. VS Code's port forwarding magic makes them both accessible to your local browser.
