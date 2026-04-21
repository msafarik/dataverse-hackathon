.PHONY: install start stop restart status mcp agent ui clean test help

.DEFAULT_GOAL := help

PYTHON_VERSION := 3.12

define kill_port
	@pid=$$(lsof -ti tcp:$(1) 2>/dev/null); \
	if [ -n "$$pid" ]; then kill $$pid 2>/dev/null || true; fi
endef

define check_port
	@if lsof -ti tcp:$(1) >/dev/null 2>&1; then \
		echo "  $(2) ($(1)): running"; \
	else \
		echo "  $(2) ($(1)): stopped"; \
	fi
endef

define wait_for_port
	@echo "Waiting for port $(1)..."; \
	for i in $$(seq 1 30); do \
		if lsof -ti tcp:$(1) >/dev/null 2>&1; then break; fi; \
		sleep 0.5; \
	done; \
	if ! lsof -ti tcp:$(1) >/dev/null 2>&1; then \
		echo "ERROR: Service on port $(1) failed to start"; exit 1; \
	fi
endef

install: ## Install all dependencies
	@echo "Installing MCP server..."
	@cd mcp-server && (test -d .venv || uv venv --python $(PYTHON_VERSION)) && . .venv/bin/activate && uv pip install -e ".[dev]"
	@echo "Installing Agent..."
	@cd agent && (test -d .venv || uv venv --python $(PYTHON_VERSION)) && . .venv/bin/activate && uv pip install -e ".[dev]"
	@echo "Installing UI..."
	@cd ui && (test -f .env || cp env.template .env) && npm ci
	@echo "All dependencies installed."

start: ## Start all services
	@$(MAKE) mcp
	$(call wait_for_port,5001)
	@$(MAKE) agent
	$(call wait_for_port,5002)
	@$(MAKE) ui
	@echo ""
	@echo "All services started:"
	@echo "  MCP Server: http://localhost:5001"
	@echo "  Agent:      http://localhost:5002"
	@echo "  UI:         http://localhost:5173"

stop: ## Stop all services
	@echo "Stopping all services..."
	$(call kill_port,5001)
	$(call kill_port,5002)
	$(call kill_port,5003)
	$(call kill_port,5173)
	@echo "All services stopped."

restart: stop start ## Restart all services

mcp: ## Start MCP server (port 5001)
	@cd mcp-server && . .venv/bin/activate && python -m template_mcp_server.src.main &
	@echo "MCP server starting on http://localhost:5001"

agent: ## Start Agent (port 5002)
	@cd agent && . .venv/bin/activate && python -m template_agent.src.main &
	@echo "Agent starting on http://localhost:5002"

ui: ## Start UI dev server (port 5173)
	@cd ui && npm run dev &
	@echo "UI starting on http://localhost:5173"

status: ## Check which services are running
	@echo "Service status:"
	$(call check_port,5001,MCP Server)
	$(call check_port,5002,Agent)
	$(call check_port,5173,UI)

test: ## Run tests for all components
	@echo "Testing MCP server..."
	@cd mcp-server && .venv/bin/python -m pytest
	@echo "Testing Agent..."
	@cd agent && .venv/bin/python -m pytest

clean: ## Remove all venvs and node_modules
	@rm -rf mcp-server/.venv agent/.venv ui/node_modules
	@echo "Cleaned all dependencies."

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*##' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*##"}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'
