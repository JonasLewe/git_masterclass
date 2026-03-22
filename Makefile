.PHONY: help test run lint clean docker-build docker-run

help: ## Show this help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

test: ## Run tests
	cd practice_files && python -m pytest webapp/tests/ -v

run: ## Run the development server
	cd practice_files && flask --app webapp.app run --debug

lint: ## Run linter
	flake8 practice_files/webapp/ --max-line-length=100

clean: ## Clean up generated files
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -name "*.pyc" -delete 2>/dev/null || true

docker-build: ## Build Docker image
	docker build -f practice_files/infrastructure/Dockerfile -t taskflow .

docker-run: ## Run with Docker Compose
	cd practice_files/infrastructure && docker compose up
