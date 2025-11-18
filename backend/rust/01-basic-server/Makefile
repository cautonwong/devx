# Makefile for backend/rust/01-basic-server

.PHONY: build run clean

# Rust application name
APP_NAME := basic-server

# Build the Rust application
build:
	@echo "--- [Rust] Building $(APP_NAME) ---"
	@cargo build --release

# Run the Rust application
run: build
	@echo "--- [Rust] Running $(APP_NAME) ---"
	@./target/release/$(APP_NAME)

# Clean build artifacts
clean:
	@echo "--- [Rust] Cleaning $(APP_NAME) ---"
	@cargo clean
