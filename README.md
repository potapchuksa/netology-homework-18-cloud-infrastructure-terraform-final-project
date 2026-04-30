# Финальный проект: Инфраструктура для веб-приложения (Netology DevOps)

## Архитектура
- **Cloud Provider**: Yandex Cloud
- **IaC**: Terraform (backend: Yandex Object Storage)
- **Compute**: Compute Cloud (Ubuntu 20.04 LTS, cloud-init)
- **Container**: Docker + Docker Compose
- **Registry**: Container Registry (публичный доступ для pull)
- **Database**: Managed MySQL 8.0 (PRESTABLE)
- **Network**: VPC, Security Groups, public subnet
- **App**: Python/FastAPI + Uvicorn (multistage Dockerfile, non-root user)

### Предварительные требования
- Установленные: `terraform`, `docker`, `yc`
- Настроенный сервисный аккаунт с ролями `editor` и `resource-manager.admin` на целевую папку
- Доступ к веб-консоли Yandex Cloud или CLI `yc` (опционально, для ручных проверок)
- Склонированный репозиторий

### Настройка S3-бэкенда
Terraform хранит состояние удалённо в `Yandex Object Storage`. Настройка занимает 2 минуты:

1. **Создайте статический ключ доступа:**
   ```bash
   yc iam key create
   ```

   В выводе появятся `access_key_id` и `secret_access_key`.

2. **Добавьте ключи в файл `credentials`:**

    Откройте ~/.aws/credentials и вставьте значения:
   ```ini
   [default]
   aws_access_key_id = <access_key_id>
   aws_secret_access_key = <secret_access_key>
   ```

## Быстрый старт (автоматический деплой)

### Развёртывание в 3 команды

1. **Инициализация инфраструктуры**

   В папке `terraform`
   ```bash
   terraform init
   terraform apply -auto-approve
   ```

2. **Деплой приложения** ([скрипт](app/deploy.sh) из папки `app` автоматически: соберёт образ, зальёт в Container Registry, сгенерирует .env с учётными данными из Terraform, скопирует файлы на ВМ и запустит контейнер)

   ```bash
   app/deploy.sh
   ```

3. **Проверка**
   ```bash
   curl http://<VM_IP>
   curl http://<VM_IP>/requests
   ```

## Ручной деплой

Если автоматический скрипт не подходит, выполните шаги вручную:

В папке `app/`

1. **Получаем `ID нового реестра`, `IP ВМ`, `хост БД` и другие переменные из `Terraform`**
   ```bash
   export REGISTRY_ID=$(terraform -chdir=../terraform output -raw registry_id)
   export VM_IP=$(terraform -chdir=../terraform output -raw vm_public_ip)
   export DB_HOST=$(terraform -chdir=../terraform output -raw mysql_host)
   export DB_PORT=$(terraform -chdir=../terraform output -raw mysql_port)
   export DB_NAME=$(terraform -chdir=../terraform output -raw mysql_db_name)
   export DB_USER=$(terraform -chdir=../terraform output -raw mysql_user)
   export DB_PASSWORD=$(terraform -chdir=../terraform output -raw mysql_password)
   ```

2. **Сборка образа и отправка в реестр**
   ```bash
   yc container registry configure-docker
   docker build -t cr.yandex/$REGISTRY_ID/final-app:latest -f Dockerfile.python .
   docker push cr.yandex/$REGISTRY_ID/final-app:latest
   ```

3. **Проверка (опционально)**
   ```bash
   yc container repository list
   yc container image list
   ```

4. **Правим `.env` файл**
   ```bash
   grep -q "^DB_HOST=" .env && sed -i "s|^DB_HOST=.*|DB_HOST=$DB_HOST|" .env || echo "DB_HOST=$DB_HOST" >> .env
   grep -q "^DB_PORT=" .env && sed -i "s|^DB_PORT=.*|DB_PORT=$DB_PORT|" .env || echo "DB_PORT=$DB_PORT" >> .env
   grep -q "^DB_NAME=" .env && sed -i "s|^DB_NAME=.*|DB_NAME=$DB_NAME|" .env || echo "DB_NAME=$DB_NAME" >> .env
   grep -q "^DB_USER=" .env && sed -i "s|^DB_USER=.*|DB_USER=$DB_USER|" .env || echo "DB_USER=$DB_USER" >> .env
   grep -q "^DB_PASSWORD=" .env && sed -i "s|^DB_PASSWORD=.*|DB_PASSWORD=$DB_PASSWORD|" .env || echo "DB_PASSWORD=$DB_PASSWORD" >> .env
   ```

5. **Пересоздаём `docker-compose.yml`**
   ```bash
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
   ```

6. **Копируем `docker-compose.yml` и `.env` на ВМ**
   ```bash
   scp docker-compose.yml .env ubuntu@$VM_IP:~/final-app/
   ```

7. **Подключение к ВМ по `ssh` и запуск контейнера**
   ```bash
   ssh ubuntu@$VM_IP "cd ~/final-app && docker compose up -d"
   ssh ubuntu@$VM_IP "cd ~/final-app && docker compose ps" # проверка опционально
   ```

8. **Проверка**
   ```bash
   curl http://$VM_IP
   curl http://$VM_IP/requests
   ```

## Управление секретами через Lockbox

Пароль для подключения к БД хранится в [Yandex Lockbox](https://cloud.yandex.ru/docs/lockbox/), а не в коде или переменных.

** Дополнение к предварительным требованиям**
Сервисный аккаунт должен иметь роль `lockbox.payloadViewer`

**Как это работает:**
1. `random_password` генерирует стойкий пароль при создании кластера
2. `yandex_lockbox_secret_version_hashed` сохраняет его в Lockbox (в `terraform.tfstate` попадает только хеш)
3. `data`-source читает пароль обратно для передачи в БД и генерации `.env`

**Преимущества:**
- Пароль не хранится в `.tfvars`, `.git`, `terraform.tfstate` (в открытом виде)
- Поддержка ротации через версионирование секретов
- Соответствует best practices для управления инфраструктурными секретами

**Запуск с Lockbox:**
Все шаги деплоя остались неизменными. Скрипт deploy.sh и процесс запуска приложения работают без изменений.

## Скриншоты

1. **Результат работы `terraform`**

![](img/img-01-01.png)

2. **Выполнение скрипта `deploy.sh`**

![](img/img-01-02.png)

![](img/img-01-03.png)

3. **Ручной деплой**

![](img/img-01-04.png)

![](img/img-01-05.png)

![](img/img-01-06.png)

![](img/img-01-07.png)

![](img/img-01-08.png)

4. **Чтение сгенерированного пароля** (хранится в `LockBox` выводится через `output`)

![](img/img-01-09.png)
