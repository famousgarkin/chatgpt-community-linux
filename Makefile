SHELL := /usr/bin/env bash
.SHELLFLAGS := -euo pipefail -c

UPSTREAM_DIR ?= upstream
UPSTREAM_REPOSITORY ?= https://github.com/ilysenko/codex-desktop-linux.git
APPIMAGE_TOOL ?= $(HOME)/.local/bin/appimagetool
COMPOSE_COMMAND ?= $(shell \
	if command -v podman >/dev/null 2>&1 && podman info >/dev/null 2>&1; then \
		podman_compose_output="$$(podman compose version 2>&1 || true)"; \
		if printf '%s\n' "$$podman_compose_output" | grep -Eq '(^|/)podman-compose([[:space:]]|$$)'; then \
			echo 'podman compose'; \
		elif command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1 \
			&& docker compose version >/dev/null 2>&1; then \
			echo 'docker compose'; \
		fi; \
	elif command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1 \
		&& docker compose version >/dev/null 2>&1; then \
		echo 'docker compose'; \
	fi)

.PHONY: appimage release-version

appimage:
	@if [ "$${IN_BUILD_CONTAINER:-0}" = 1 ]; then \
		$(MAKE) --no-print-directory _build-appimage; \
	else \
		test -n "$(COMPOSE_COMMAND)" || { echo "Podman Compose or Docker Compose is required" >&2; exit 1; }; \
		$(COMPOSE_COMMAND) version >/dev/null || { echo "Selected Compose provider is not working" >&2; exit 1; }; \
		HOST_UID=$$(id -u) HOST_GID=$$(id -g) $(COMPOSE_COMMAND) run --build --rm builder sh -c 'make IN_BUILD_CONTAINER=1 appimage && chown -R "$$HOST_UID:$$HOST_GID" upstream/dist'; \
	fi

_build-appimage: _build-upstream
	APPIMAGETOOL="$(APPIMAGE_TOOL)" \
	PACKAGE_DISPLAY_NAME="ChatGPT Community" \
	PACKAGE_COMMENT="Community Linux distribution based on OpenAI ChatGPT" \
	$(MAKE) -C "$(UPSTREAM_DIR)" appimage \
		PACKAGE_VERSION="$(shell $(MAKE) --no-print-directory release-version)"

release-version:
	@node -e 'const fs=require("fs"); const path="$(UPSTREAM_DIR)/codex-app/.codex-linux/build-info.json"; const info=JSON.parse(fs.readFileSync(path,"utf8")); const text=JSON.stringify(info); const fileName=text.match(/chatgpt_[^" ]+_(?:amd64|arm64)\.deb/)?.[0] || ""; const version=fileName.match(/^chatgpt_(.+)_(?:amd64|arm64)\.deb$$/)?.[1] || ""; if (!version) process.exit(1); process.stdout.write(version);'

_prepare-upstream:
	@if [ -d "$(UPSTREAM_DIR)/.git" ]; then \
		test "$$(git -C "$(UPSTREAM_DIR)" remote get-url origin)" = "$(UPSTREAM_REPOSITORY)" || { echo "Upstream remote does not match UPSTREAM_REPOSITORY" >&2; exit 1; }; \
		git -C "$(UPSTREAM_DIR)" pull --ff-only; \
	else \
		git clone "$(UPSTREAM_REPOSITORY)" "$(UPSTREAM_DIR)"; \
	fi

_build-upstream: _prepare-upstream
	$(MAKE) -C "$(UPSTREAM_DIR)" build-app
