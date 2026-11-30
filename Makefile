SHELL := /bin/bash

BASH_SCRIPTS := $(shell find scripts macos -name '*.sh' -type f)
ZSH_FILES := dots/.zshenv dots/.zshrc dots/.aliases dots/.exports $(wildcard dots/.zsh.d/*.zsh)

.DEFAULT_GOAL := help
.PHONY: help lint shellcheck zsh-syntax format format-check hooks

help:
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-14s %s\n", $$1, $$2}'

lint: shellcheck zsh-syntax format-check

shellcheck:
	@command -v shellcheck >/dev/null || { echo "shellcheck not installed (brew install shellcheck)"; exit 1; }
	shellcheck -x $(BASH_SCRIPTS)

zsh-syntax:
	@for f in $(ZSH_FILES); do zsh -n "$$f" || exit 1; done

format-check:
	@command -v shfmt >/dev/null || { echo "shfmt not installed (brew install shfmt)"; exit 1; }
	shfmt -d -i 4 -ci $(BASH_SCRIPTS)

format:
	shfmt -w -i 4 -ci $(BASH_SCRIPTS)

hooks:
	git config core.hooksPath .githooks
	@echo "Git hooks enabled (.githooks/)"
