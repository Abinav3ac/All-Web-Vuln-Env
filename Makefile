SHELL := /bin/bash
COMPOSE := docker compose
CRAPI_VERSION ?= latest

.PHONY: init reset-env up up-legacy up-all lab down down-all ps logs clean check check-strict pull \
	crapi crapi-down pygoat pygoat-down vulnerableapp vulnerableapp-down dvws dvws-down update

# Fetch the four upstream projects that maintain their own Compose stacks.
# Their source is not vendored here, keeping this repository small and making
# each upstream stack's own updates authoritative.
init:
	bash scripts/init-labs.sh
	@test -f .env || cp .env.example .env

reset-env:
	cp .env.example .env

# The default profile is all nine services in the root compose project.
up:
	$(COMPOSE) --profile core up -d --build

up-legacy:
	$(COMPOSE) --profile legacy up -d --build

# Start the complete 13-lab suite. The four independent stacks retain their
# own Compose files and projects; this target is the single suite entrypoint.
up-all: init
	$(COMPOSE) --profile all up -d --build
	$(MAKE) crapi
	$(MAKE) pygoat
	$(MAKE) vulnerableapp
	$(MAKE) dvws
	@echo "All lab Compose projects have been started. Run 'make check' for HTTP liveness."

lab:
	@test -n "$(LAB)" || (echo "Usage: make lab LAB=<service[s]>" && exit 1)
	$(COMPOSE) up -d --build $(LAB)

down:
	$(COMPOSE) --profile all down

down-all:
	-$(MAKE) crapi-down
	-$(MAKE) pygoat-down
	-$(MAKE) vulnerableapp-down
	-$(MAKE) dvws-down
	$(COMPOSE) --profile all down

ps:
	$(COMPOSE) --profile all ps

logs:
	$(COMPOSE) --profile all logs -f

clean:
	$(COMPOSE) --profile all down --volumes --remove-orphans
	@if [ -f labs/crapi/deploy/docker/docker-compose.yml ]; then cd labs/crapi/deploy/docker && $(COMPOSE) --compatibility down --volumes; fi
	@if [ -f labs/pygoat/docker-compose.yml ]; then cd labs/pygoat && $(COMPOSE) -f docker-compose.yml -f ../../compose-overrides/pygoat.yml down --volumes; fi
	@if [ -f labs/vulnerableapp/docker-compose.yml ]; then cd labs/vulnerableapp && $(COMPOSE) -f docker-compose.yml -f ../../compose-overrides/vulnerableapp.yml down --volumes; fi
	@if [ -f labs/dvws-node/docker-compose.yml ]; then cd labs/dvws-node && EXPRESS_JS_PORT=8087 $(COMPOSE) -f docker-compose.yml -f ../../compose-overrides/dvws-node.yml down --volumes; fi

check:
	bash scripts/smoke-test.sh

check-strict:
	bash scripts/smoke-test.sh --strict

pull:
	$(COMPOSE) --profile all pull

# Heavy / independent upstream Compose projects.
crapi: init
	cd labs/crapi/deploy/docker && VERSION="$(CRAPI_VERSION)" $(COMPOSE) --compatibility up -d

crapi-down:
	@if [ -f labs/crapi/deploy/docker/docker-compose.yml ]; then cd labs/crapi/deploy/docker && $(COMPOSE) --compatibility down; fi

pygoat: init
	cd labs/pygoat && $(COMPOSE) -f docker-compose.yml -f ../../compose-overrides/pygoat.yml up -d

pygoat-down:
	@if [ -f labs/pygoat/docker-compose.yml ]; then cd labs/pygoat && $(COMPOSE) -f docker-compose.yml -f ../../compose-overrides/pygoat.yml down; fi

vulnerableapp: init
	cd labs/vulnerableapp && $(COMPOSE) -f docker-compose.yml -f ../../compose-overrides/vulnerableapp.yml up -d

vulnerableapp-down:
	@if [ -f labs/vulnerableapp/docker-compose.yml ]; then cd labs/vulnerableapp && $(COMPOSE) -f docker-compose.yml -f ../../compose-overrides/vulnerableapp.yml down; fi

dvws: init
	cd labs/dvws-node && EXPRESS_JS_PORT=8087 $(COMPOSE) -f docker-compose.yml -f ../../compose-overrides/dvws-node.yml up -d --build

dvws-down:
	@if [ -f labs/dvws-node/docker-compose.yml ]; then cd labs/dvws-node && EXPRESS_JS_PORT=8087 $(COMPOSE) -f docker-compose.yml -f ../../compose-overrides/dvws-node.yml down; fi

# Refresh upstream source checkouts and the images referenced by the root file.
update: init
	@for repo in crapi pygoat vulnerableapp dvws-node; do git -C "labs/$$repo" pull --ff-only; done
	$(COMPOSE) --profile all pull
	cd labs/crapi/deploy/docker && VERSION="$(CRAPI_VERSION)" $(COMPOSE) --compatibility pull
	cd labs/pygoat && $(COMPOSE) -f docker-compose.yml -f ../../compose-overrides/pygoat.yml pull
	cd labs/vulnerableapp && $(COMPOSE) -f docker-compose.yml -f ../../compose-overrides/vulnerableapp.yml pull
	cd labs/dvws-node && EXPRESS_JS_PORT=8087 $(COMPOSE) -f docker-compose.yml -f ../../compose-overrides/dvws-node.yml pull
	@echo "Review upstream changes and run 'make check' before using the refreshed suite."
