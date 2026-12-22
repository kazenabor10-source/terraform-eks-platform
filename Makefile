TF      ?= tofu
MODULES := $(wildcard modules/*)
ROOTS   := bootstrap environments/dev environments/prod

.PHONY: check fmt validate lint test

check: fmt validate lint test

fmt:
	$(TF) fmt -check -recursive

validate:
	@set -e; for d in $(ROOTS); do echo "== $$d"; \
	  $(TF) -chdir=$$d init -backend=false -input=false >/dev/null; $(TF) -chdir=$$d validate; done

lint:
	tflint --init
	tflint --recursive --config "$(CURDIR)/.tflint.hcl"

test:
	@set -e; for d in $(MODULES); do echo "== $$d"; \
	  $(TF) -chdir=$$d init -backend=false -input=false >/dev/null; $(TF) -chdir=$$d test; done
