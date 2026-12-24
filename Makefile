SHELL := /bin/bash
COMPOSE := docker compose

.PHONY: init reset-env up up-legacy up-all lab down ps logs clean check \
        crapi crapi-down pygoat pygoat-down vulnerableapp vulnerableapp-down \
        dvws dvws-down update update-submodules pull

# -----------------------------------------------------------------------------
# One-time setup
# -----------------------------------------------------------------------------
# NOT required before `docker compose up --build` - the 9-lab core project
# (NodeGoat included) builds/pulls fully standalone from a plain clone. This
# only fetches the submodules for the 4 heavy, on-demand labs (crapi,
# pygoat, vulnerableapp, dvws-node) and is a safety net for a
# deleted/corrupted .env.
init:
	git submodule update --init --recursive
	test -f .env || cp .env.example .env
	@echo "Heavy-lab submodules fetched. Run 'docker compose up --build' (everything) or 'make up' (core labs only)."

reset-env:
	cp .env.example .env
	@echo ".env reset to the project defaults."

# -----------------------------------------------------------------------------
# Core compose project (profiles: core / legacy / all)
#
# Plain `docker compose up --build` (no make, no flags) already starts
# EVERYTHING in docker-compose.yml, because .env sets COMPOSE_PROFILES=all.
# These targets are for when you want LESS than everything:
# -----------------------------------------------------------------------------
up: ## core labs only (everything except the legacy/unmaintained Hackazon)
	$(COMPOSE) --profile core up -d --build

up-legacy: ## legacy-profile labs only (currently: Hackazon + its DB)
	$(COMPOSE) --profile legacy up -d --build

up-all: ## explicit equivalent of plain `docker compose up --build`
	$(COMPOSE) --profile all up -d --build

# Start exactly one lab (and whatever it depends on), e.g.:
#   make lab LAB=dvwa
#   make lab LAB="mutillidae mutillidae-db mutillidae-ldap"
lab:
	@test -n "$(LAB)" || (echo "Usage: make lab LAB=<service[s]>" && exit 1)
	$(COMPOSE) up -d --build $(LAB)

down:
	$(COMPOSE) --profile all down

ps:
	$(COMPOSE) --profile all ps

logs:
	$(COMPOSE) --profile all logs -f

clean: ## Stop everything and remove volumes - THIS DELETES ALL LAB DATA
	$(COMPOSE) --profile all down --volumes --remove-orphans
	-$(MAKE) crapi-down
	-$(MAKE) pygoat-down
	-$(MAKE) vulnerableapp-down
	-$(MAKE) dvws-down

check:
	bash scripts/smoke-test.sh

# Also fails if a heavy lab (crapi/pygoat/vulnerableapp) you've started
# separately isn't responding - use this after `make crapi` etc., or in CI.
check-strict:
	bash scripts/smoke-test.sh --strict

pull:
	$(COMPOSE) --profile all pull

# -----------------------------------------------------------------------------
# Heavy / independent labs (each owns its own compose project and lifecycle)
# -----------------------------------------------------------------------------
crapi:
	cd labs/crapi/deploy/docker && VERSION=latest $(COMPOSE) -f docker-compose.yml --compatibility up -d

crapi-down:
	cd labs/crapi/deploy/docker && $(COMPOSE) -f docker-compose.yml --compatibility down --volumes

pygoat:
	cd labs/pygoat && $(COMPOSE) up -d

pygoat-down:
	cd labs/pygoat && $(COMPOSE) down --volumes

vulnerableapp:
	cd labs/vulnerableapp && $(COMPOSE) pull && $(COMPOSE) up -d

vulnerableapp-down:
	cd labs/vulnerableapp && $(COMPOSE) down --volumes

dvws:
	cd labs/dvws-node && $(COMPOSE) up -d --build

dvws-down:
	cd labs/dvws-node && $(COMPOSE) down --volumes

# -----------------------------------------------------------------------------
# Keeping the environment current
# -----------------------------------------------------------------------------
# Updates submodules to the latest commit on their tracked branch and re-pulls
# every pinned image tag. Run this on a schedule (see .github/workflows) or
# manually before a training session. Always run `make check` afterwards.
update-submodules:
	git submodule update --remote --merge

update: update-submodules pull
	@echo "Submodules fast-forwarded and images re-pulled. Review 'git diff' before committing."
