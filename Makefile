TERRAFORM_ROOTS := 00-bootstrap 01-organization

.PHONY: fmt validate

fmt:
	terraform fmt -recursive

validate:
	@set -e; \
	for root in $(TERRAFORM_ROOTS); do \
		terraform -chdir=$$root init -backend=false -input=false >/dev/null; \
		terraform -chdir=$$root validate; \
	done
