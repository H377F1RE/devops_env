#!/bin/bash
echo "Remove containers"
docker rm -f flask_postgres_env_app postgres_env_db >> /dev/null
echo "Create volume"
docker volume create flask_env_db >> /dev/null
echo "Run postgres"
docker run -d \
  --name postgres_env_db \
  --env-file .env \
  -v flask_env_db:/var/lib/postgresql/data \
  -v $(pwd)/init_db.sql:/docker-entrypoint-initdb.d/init_db.sql \
  -p 5432:5432 \
  postgres:17 >> /dev/null

echo "Build project"
docker build -t flask-env-app . >> /dev/null
echo "Run project"
docker run -d \
  --name flask_postgres_env_app \
  --link postgres_env_db:db \
  -p 5000:5000 \
  --env-file .env \
  flask-env-app >> /dev/null

echo "Open http://localhost:5000/list"
sleep 2s
echo "Send test message"
curl -X POST http://localhost:5000/add -H "Content-Type: application/json" -d '{"text": "Test task from docker"}'
echo "Get messages"
curl http://localhost:5000/list
