COMPOSE_FILE  := ./srcs/docker-compose.yml
COMPOSE       := docker compose -f $(COMPOSE_FILE)

DATA_DIR      := /home/user1/data
MARIADB_DIR   := $(DATA_DIR)/mariadb
WORDPRESS_DIR := $(DATA_DIR)/wordpress

all: up

prepare:
	@mkdir -p $(MARIADB_DIR)
	@mkdir -p $(WORDPRESS_DIR)

build: prepare
	@$(COMPOSE) build

up: prepare
	@$(COMPOSE) up -d --build

down:
	@$(COMPOSE) down --remove-orphans

stop:
	@$(COMPOSE) stop

start:
	@$(COMPOSE) start

restart:
	@$(COMPOSE) restart

clean:
	@$(COMPOSE) down --rmi local --remove-orphans

fclean:
	@$(COMPOSE) down --rmi all -v --remove-orphans
	@if [ "$(DATA_DIR)" != "/home/user1/data" ]; then \
		echo "Error: refusing to delete unexpected directory: $(DATA_DIR)"; \
		exit 1; \
	fi
	@sudo rm -rf $(MARIADB_DIR) $(WORDPRESS_DIR)

re:
	@$(MAKE) fclean
	@$(MAKE) all

logs:
	@$(COMPOSE) logs -f

status:
	@$(COMPOSE) ps

.PHONY: all prepare build up down stop start restart clean fclean re logs status
