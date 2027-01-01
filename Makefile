.PHONY: fmt validate

fmt:
	terraform fmt -recursive

validate:
	terraform validate
