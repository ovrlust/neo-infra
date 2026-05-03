.PHONY: up down restart logs deploy pull clean

up:
	docker compose up -d --build

down:
	docker compose down

restart:
	docker compose restart neo-bot

logs:
	docker compose logs -f neo-bot

deploy:
	git pull origin main && docker compose up -d --build --remove-orphans && docker image prune -f

pull:
	docker compose pull

clean:
	docker compose down -v --remove-orphans && docker image prune -af
