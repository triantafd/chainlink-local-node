# Makefile for Chainlink Local Node Project

.PHONY: help install

help: ## Show available commands
	@echo "Available commands:"
	@echo "  make install    Install all dependencies using forge"
	@echo "  make help       Show this help message"

install: ## Install all dependencies using forge
	@echo "Installing dependencies with forge..."
	forge install foundry-rs/forge-std@v1.8.2 --no-git
	forge install transmissions11/solmate@v6 --no-git
	forge install smartcontractkit/chainlink@v2.20.0 --no-git
	@echo "✅ Dependencies installed successfully!"
	@echo ""
	@echo "Libraries installed:"
	@ls -la lib/ | grep "^d" | awk '{print "  - " $$9}' | grep -v "^\s*-\s*$$"

.DEFAULT_GOAL := help 