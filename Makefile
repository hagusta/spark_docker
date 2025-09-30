psql_dir=`find ${HOME}/workspace -name "docker-compose.yml" 2> /dev/null | grep postgres | xargs dirname`
msql_dir=`find ${HOME}/workspace -name "docker-compose.yml" 2> /dev/null | grep mysql | xargs dirname`

all: network run-d psql-up mysql-up

all-stop: stop mysql-stop psql-stop

all-down: down mysql-down psql-down

network:
	docker network inspect share-net > /dev/null 2>&1 || docker network create share-net

mysql-down:
	cd $(msql_dir) && docker-compose -f $(msql_dir)/docker-compose.yml down

mysql-up:
	make mysql-down && cd $(msql_dir) && docker-compose up -d

mysql-stop:
	cd $(msql_dir) && docker-compose stop 

psql-down:
	cd $(psql_dir) && docker-compose -f $(psql_dir)/docker-compose.yml down

psql-up:
	make psql-down && cd $(psql_dir) && docker-compose up -d

psql-stop:
	cd $(psql_dir) && docker-compose stop

build:
	docker-compose build

build-nc:
	docker-compose build --no-cache

build-progress:
	docker-compose build --no-cache --progress=plain

down:
	docker-compose down --volumes

run:
	make down && docker-compose up

run-2:
	make down && docker-compose up --scale spark-worker=2

run-3:
	make down && docker-compose up --scale spark-worker=3

run-d:
	make down && docker-compose up -d

stop:
	docker-compose stop

submit:
	docker exec da-spark-master spark-submit --master spark://spark-master:7077 --deploy-mode client ./apps/$(app)

jupyter:
	docker start jupyter > /dev/null 2>&1 || docker run -p 9999:8888 \
		-p 4040:4040 \
		-p 4041:4041 \
		-v /tmp:/data \
		--net=share-net \
		--name jupyter_pyspark \
		-d jupyter/pyspark-notebook

jupyter_token:
	docker logs jupyter_pyspark 2>&1 | grep '\?token\=' -m 1 | cut -d '=' -f2
