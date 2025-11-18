# Makefile for backend/python

# Include the shared versions file from the root of the monorepo
-include ../../versions.mk

.PHONY: install test lint run clean

# Define a virtual environment directory
VENV_DIR := .venv

# Python executable within the virtual environment
PYTHON := $(VENV_DIR)/bin/python
PIP := $(VENV_DIR)/bin/pip

# Default target
all: install

# Create and activate virtual environment, then install dependencies
$(VENV_DIR): requirements.txt
	@echo "--- [Python] Setting up virtual environment ---"
	@python3 -m venv $(VENV_DIR)
	@$(PIP) install -r requirements.txt
	@echo "--- [Python] Virtual environment ready ---"

install: $(VENV_DIR)

# Run tests
test: install
	@echo "--- [Python] Running tests ---"
	@$(PYTHON) -m pytest

# Run linter and formatter
lint: install
	@echo "--- [Python] Running Ruff linter and formatter ---"
	@$(PYTHON) -m ruff check .
	@$(PYTHON) -m ruff format . --check

format: install
	@echo "--- [Python] Running Ruff formatter ---"
	@$(PYTHON) -m ruff format .

# Run the basic server example
run-basic-server: install
	@echo "--- [Python] Running 01-basic-server ---"
	@$(PYTHON) 01-basic-server/main.py

# Run the postgres API example
run-postgres-api: install
	@echo "--- [Python] Running 02-postgres-api ---"
	@$(PYTHON) -m uvicorn 02-postgres-api.main:app --host 0.0.0.0 --port 3004 --reload

# Run the full API example
run-full-api: install
	@echo "--- [Python] Running 03-full-api ---"
	@$(PYTHON) -m uvicorn 03-full-api.main:app --host 0.0.0.0 --port 3005 --reload

# --- Database Examples (PostgreSQL) ---
run-db-pg-connect-test: install
	@echo "--- [Python] Running database/postgresql/01-connect-test.py ---"
	@$(PYTHON) ../../database/postgresql/01-connect-test.py

run-db-pg-schema-init: install
	@echo "--- [Python] Running database/postgresql/02-schema-init.py ---"
	@$(PYTHON) ../../database/postgresql/02-schema-init.py

run-db-pg-crud: install
	@echo "--- [Python] Running database/postgresql/03-crud-operations.py ---"
	@$(PYTHON) ../../database/postgresql/03-crud-operations.py

# --- Database Examples (MongoDB) ---
run-db-mg-connect-test: install
	@echo "--- [Python] Running database/mongodb/01-connect-test.py ---"
	@$(PYTHON) ../../database/mongodb/01-connect-test.py

run-db-mg-collection-init: install
	@echo "--- [Python] Running database/mongodb/02-collection-init.py ---"
	@$(PYTHON) ../../database/mongodb/02-collection-init.py

run-db-mg-crud: install
	@echo "--- [Python] Running database/mongodb/03-crud-operations.py ---"
	@$(PYTHON) ../../database/mongodb/03-crud-operations.py

# --- Database Examples (SQLite) ---
run-db-sl-crud: install
	@echo "--- [Python] Running database/sqlite/03-crud-operations.py ---"
	@$(PYTHON) ../../database/sqlite/03-crud-operations.py

# --- Alembic Database Migrations ---
alembic-init: install
	@echo "--- [Python] Initializing Alembic migrations ---"
	@$(PYTHON) -m alembic init migrations

db-up:
	@echo "--- [Python] Ensuring database services are up ---"
	@docker compose up -d postgresql

alembic-revision: install db-up
	@echo "--- [Python] Creating new Alembic migration revision ---"
	@docker compose run --rm -e FLUTTER_VERSION=$(FLUTTER_VERSION) devcontainer $(PYTHON) -m alembic revision --autogenerate -m "$(MESSAGE)"

alembic-upgrade: install db-up
	@echo "--- [Python] Applying Alembic migrations ---"
	@docker compose run --rm -e FLUTTER_VERSION=$(FLUTTER_VERSION) devcontainer $(PYTHON) -m alembic upgrade head

# Clean virtual environment and build artifacts
clean:
