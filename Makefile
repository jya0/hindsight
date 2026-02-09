IMAGE_NAME := hindsight:latest
DOCKERFILE := docker/standalone/Dockerfile
ENV_FILE := .env

.PHONY: all build run stop clean help

help:
	@echo "Hindsight Makefile"
	@echo "------------------"
	@echo "make build    - Build the Docker image (FULL - includes local models)"
	@echo "make build-slim - Build the Docker image (SLIM - no local models)"
	@echo "make run      - Run the container (requires .env file)"
	@echo "make stop     - Stop the running container"
	@echo "make clean    - Remove the Docker image"
	@echo "make dev      - Run with hot reloading (docker-compose)"
	@echo "make dev-down - Stop dev environment"
	@echo "make logs     - View container logs"

dev:
	@if [ ! -f $(ENV_FILE) ]; then \
		echo "Error: $(ENV_FILE) not found. Please create it from .env.example"; \
		exit 1; \
	fi
	@echo "Starting Hindsight in DEV mode (hot reload)..."
	docker-compose up -d
	@echo "Dev environment running!"
	@echo "API:           http://localhost:8888"
	@echo "Logs:          docker-compose logs -f"

dev-down:
	@echo "Stopping dev environment..."
	docker-compose down

build:
	@echo "Building Docker image $(IMAGE_NAME) (FULL)..."
	docker build -f $(DOCKERFILE) -t $(IMAGE_NAME) .

build-slim:
	@echo "Building Docker image $(IMAGE_NAME) (SLIM - No Local Models)..."
	docker build -f $(DOCKERFILE) \
		--build-arg INCLUDE_LOCAL_MODELS=false \
		-t $(IMAGE_NAME) .


run:
	@if [ ! -f $(ENV_FILE) ]; then \
		echo "Error: $(ENV_FILE) not found. Please create it from .env.example"; \
		exit 1; \
	fi
	@echo "Starting Hindsight container..."
	docker run -d \
		--name hindsight \
		-p 8888:8888 \
		-p 9999:9999 \
		--env-file $(ENV_FILE) \
		$(IMAGE_NAME)
	@echo "Hindsight is running!"
	@echo "Control Plane: http://localhost:9999"
	@echo "API:           http://localhost:8888"

stop:
	@echo "Stopping container..."
	-docker stop hindsight
	-docker rm hindsight

clean: stop
	@echo "Removing image..."
	-docker rmi $(IMAGE_NAME)

logs:
	docker logs -f hindsight
