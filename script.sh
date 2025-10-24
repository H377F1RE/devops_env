#!/bin/bash
docker rm -f flask_env_app env_db
docker volume create flask_env_db
docker run -d \
  --name env_db \
  --env-file .env \
  -v flask_env_db:/var/lib/postgresql/data \
  -v $(pwd)/init_db.sql:/docker-entrypoint-initdb.d/init_db.sql \
  -p 5432:5432 \
  postgres:17

docker build -t flask-env-app .

docker run -d \
  --name flask_env_app \
  --link env_db:db \
  -p 5000:5000 \
  --env-file .env \
  flask-env-app

echo "Open http://localhost:5000"
