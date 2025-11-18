# Makefile for backend/go/03-full-api

.PHONY: build run clean

# Go application name
APP_NAME := full-api

# Build the Go application
build:
	@echo "--- [Go] Building $(APP_NAME) ---"
	@go build -o $(APP_NAME) main.go

# Run the Go application
run: build
	@echo "--- [Go] Running $(APP_NAME) ---"
	@./$(APP_NAME)

# Clean build artifacts
clean:
	@echo "--- [Go] Cleaning $(APP_NAME) ---"
	@rm -f $(APP_NAME)
