# Makefile for flutter/

.PHONY: build run clean

# Flutter application directories
FLUTTER_APPS := \
	01-counter-app \
	02-state-management \
	03-api-integration

# Build all Flutter applications
build:
	@echo "--- [Flutter] Building all applications ---"
	@for app in $(FLUTTER_APPS); do \
		echo "--- [Flutter] Building $$app ---"; \
		(cd $$app && flutter build apk --debug);
	done

# Run a specific Flutter application
run/%%:
	@echo "--- [Flutter] Running $* ---"
	@cd $* && flutter run

# Clean all Flutter applications
clean:
	@echo "--- [Flutter] Cleaning all applications ---"
	@for app in $(FLUTTER_APPS); do \
		echo "--- [Flutter] Cleaning $$app ---"; \
		(cd $$app && flutter clean);
	done

# Help message
help:
	@echo "Flutter Applications Makefile"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@echo "  build           - Build all Flutter applications (debug APKs)."
	@echo "  clean           - Clean build artifacts for all Flutter applications."
	@echo "  run/<app_name>  - Run a specific Flutter application (e.g., make run/01-counter-app)."
	@echo ""
