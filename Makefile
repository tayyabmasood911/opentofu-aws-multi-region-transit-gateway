.PHONY: help fmt validate test init clean

help:
	@echo "Available commands:"
	@echo "  make init      - Initialize OpenTofu without a remote backend"
	@echo "  make fmt       - Check OpenTofu formatting recursively"
	@echo "  make validate  - Validate OpenTofu configuration"
	@echo "  make test      - Run pytest validation suite"
	@echo "  make clean     - Remove local OpenTofu and Python cache files"

init:
	tofu init -backend=false -input=false

fmt:
	tofu fmt -check -recursive

validate: init
	tofu validate

test:
	pytest -v

clean:
	rm -rf .terraform .pytest_cache __pycache__ tests/__pycache__
	find . -type f -name "*.pyc" -delete
