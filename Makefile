.PHONY: test dev

test:
	ENV=test docker compose run --rm app; \
	status=$$?; \
    ENV=test docker compose down --remove-orphans; \
    exit $$status

dev:
	ENV=dev docker compose up app; \
	status=$$?; \
	ENV=dev docker compose down --remove-orphans; \
	exit $$status
