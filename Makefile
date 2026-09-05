NAME = inception

all: up

up:
    docker compose -f srcs/docker-compose.yml up --build -d

down:
    docker compose -f srcs/docker-compose.yml down

clean: down
    docker system prune -f

fclean: clean
    sudo rm -rf /home/alde-alm/data/wp/*
    sudo rm -rf /home/alde-alm/data/db/*

re: fclean up
