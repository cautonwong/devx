# Makefile for qt/

.PHONY: build run clean

# Qt application directories
QT_APPS := \
	01-counter-app \
	02-signals-slots \
	03-list-view

# Build all Qt applications
build:
	@echo "--- [Qt] Building all applications ---"
	@for app in $(QT_APPS); do \
		echo "--- [Qt] Building $$app ---"; \
		mkdir -p $$app/build; \
		(cd $$app/build && cmake .. && make); \
	done

# Run a specific Qt application
run/%:
	@echo "--- [Qt] Running $* ---"
	@cd $* && ./build/$*

# Clean all Qt applications
clean:
	@echo "--- [Qt] Cleaning all applications ---"
	@for app in $(QT_APPS); do \
		echo "--- [Qt] Cleaning $$app ---"; \
		rm -rf $$app/build; \
	done

# Help message
help:
	@echo "Qt Applications Makefile"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@echo "  build           - Build all Qt applications."
	@echo "  clean           - Clean build artifacts for all Qt applications."
	@echo "  run/<app_name>  - Run a specific Qt application (e.g., make run/01-counter-app)."
	@echo ""
