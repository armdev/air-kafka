SHELL := /bin/bash
COMPOSE := docker compose
TOPIC ?= telegram
MSG ?= hello from air-kafka

.DEFAULT_GOAL := help
.PHONY: help env up down restart ps logs info topics produce consume stats clean

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  make %-10s %s\n", $$1, $$2}'

env: ## Create .env from .env.example if it does not exist
	@test -f .env || (cp .env.example .env && echo "Created .env from .env.example")

up: env ## Start the stack, wait until healthy, print URLs / logins / .env
	$(COMPOSE) up -d --wait
	@./scripts/info.sh

down: ## Stop the stack (data volumes are kept)
	$(COMPOSE) down

restart: down up ## Restart the stack

ps: ## Show container status
	$(COMPOSE) ps --all

logs: ## Follow logs of all services
	$(COMPOSE) logs -f --tail=100

info: env ## Print URLs, logins, .env parameters and limits
	@./scripts/info.sh

topics: ## List topics
	$(COMPOSE) exec kafka1 kafka-topics --bootstrap-server kafka1:9092 --list

produce: ## Send one message: make produce TOPIC=telegram MSG=hello
	@echo "$(MSG)" | $(COMPOSE) exec -T kafka1 kafka-console-producer --bootstrap-server kafka1:9092 --topic $(TOPIC)
	@echo "Sent to $(TOPIC): $(MSG)"

consume: ## Read a topic from the beginning (10 s timeout): make consume TOPIC=telegram
	-$(COMPOSE) exec kafka1 kafka-console-consumer --bootstrap-server kafka1:9092 --topic $(TOPIC) --from-beginning --timeout-ms 10000 2>&1 | grep -v -e TimeoutException -e "Error processing message"

stats: ## Show live memory / CPU usage against the limits
	docker stats --no-stream zookeeper kafka1 kafka2 kafka-ui

clean: ## Stop the stack and DELETE all data volumes
	$(COMPOSE) down -v
