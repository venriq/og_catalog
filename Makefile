tests:
	docker compose run --rm test; \
	docker compose down --remove-orphans
