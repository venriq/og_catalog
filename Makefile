tests:
	docker compose run --rm test; \
	status=$$?; \
    docker compose down --remove-orphans; \
    exit $$status
