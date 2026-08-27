include .env
export

.PHONY: init plan up down logs-n8n logs-postgres

init:
	terraform -chdir=n8n init

plan:
	terraform -chdir=n8n plan

up:
	terraform -chdir=n8n apply -auto-approve

down:
	terraform -chdir=n8n destroy -auto-approve

logs-n8n:
	docker logs -f n8n

logs-postgres:
	docker logs -f n8n_postgres
