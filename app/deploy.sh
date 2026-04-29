#!/bin/bash
set -e

# Опции SSH для автоматического принятия новых хостов
SSH_OPTS="-o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/dev/null"

# Переходим в папку со скриптом (работает из любой директории)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "Working directory: $(pwd)"
echo "1. Забираем данные из Terraform..."

TF_DIR="../terraform"

# Получаем все переменные
export DB_HOST=$(terraform -chdir=$TF_DIR output -raw mysql_host)
export DB_PORT=$(terraform -chdir=$TF_DIR output -raw mysql_port)
export DB_NAME=$(terraform -chdir=$TF_DIR output -raw mysql_db_name)
export DB_USER=$(terraform -chdir=$TF_DIR output -raw mysql_user)
export DB_PASSWORD=$(terraform -chdir=$TF_DIR output -raw mysql_password)
export REGISTRY_ID=$(terraform -chdir=$TF_DIR output -raw registry_id)
export VM_IP=$(terraform -chdir=$TF_DIR output -raw vm_public_ip)

echo "Registry: $REGISTRY_ID"
echo "VM: $VM_IP"

echo "2. Генерируем .env..."
cat > .env <<EOF
DB_HOST=$DB_HOST
DB_PORT=$DB_PORT
DB_NAME=$DB_NAME
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD
EOF

echo "3. Генерируем docker-compose.yml..."
cat > docker-compose.yml <<EOF
services:
  web:
    image: cr.yandex/$REGISTRY_ID/final-app:latest
    container_name: final_app
    ports:
      - "80:5000"
    env_file:
      - .env
    restart: unless-stopped
EOF

echo "4. Сборка и отправка образа..."
yc container registry configure-docker
docker build --quiet -t cr.yandex/$REGISTRY_ID/final-app:latest -f Dockerfile.python .
docker push cr.yandex/$REGISTRY_ID/final-app:latest

echo "5. Копируем конфиги на ВМ..."
scp $SSH_OPTS docker-compose.yml .env ubuntu@$VM_IP:~/final-app/

echo "6. Запуск на ВМ..."
ssh $SSH_OPTS ubuntu@$VM_IP "cd ~/final-app && docker compose up -d --force-recreate --quiet-pull"

echo "7. Проверка..."
sleep 10
# Проверка изнутри ВМ (приложение живо?)
ssh $SSH_OPTS ubuntu@$VM_IP "curl -sf --max-time 5 http://localhost" && \
  echo -e "\n - Локально: ОК" || \
  { echo " - Локально: упало"; exit 1; }

# Проверка снаружи (сеть/фаервол в порядке?)
curl -sf --max-time 10 "http://$VM_IP/requests" && \
  echo -e "\n - Снаружи: ОК" || \
  { echo -e "\n - Снаружи: нет доступа (проверь Security Group)"; exit 1; }

echo "Деплой завершён успешно! Приложение: http://$VM_IP"
