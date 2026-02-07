tests:
	docker compose run --rm test; \
	status=$$?; \
    docker compose down --remove-orphans; \
    exit $$status

dev:
	docker compose up app; \
	status=$$?; \
	docker compose down --remove-orphans; \
	exit $$status
