## Part 1. Настройка **gitlab-runner**

1. **Установка gitlab-runner**Для начала на виртуальной машине с Ubuntu Server 20.04 LTS скачиваем deb-пакет и устанавливаем его.

   **Команды для установки:**

   ```bash
   curl -LJO "https://gitlab-runner-downloads.s3.amazonaws.com/latest/deb/gitlab-runner_amd64.deb"
   sudo dpkg -i gitlab-runner_amd64.deb
   ```

   После установки проверяем наличие раннера в системе:

   ```bash
   sudo gitlab-runner --version
   ```

   *Скриншот установки:*
   ![Скриншот 1](images/01.png)
2. **Регистрация раннера в GitLab**
Регистрируем раннер для использования в проекте (например, с именем DO6_CICD).

   **Команда регистрации:**

   ```bash
   sudo gitlab-runner register
   ```

   При регистрации указываем URL GitLab и токен, полученный на странице проекта. Также назначаем нужные теги для job-ов.

   *Скриншот регистрации:*
   ![Скриншот 2](images/02.png)
3. **Валидация и проверка статуса**
   После регистрации валидируем раннер:

   ```bash
   sudo gitlab-runner verify
   ```

   Проверяем статус службы:

   ```bash
   sudo service gitlab-runner status
   ```

   Оно не работало, я переустановила:

   ```sudo
   sudo gitlab-runner install
   sudo systemctl enable gitlab-runner
   sudo systemctl start gitlab-runner```

   ```

sudo systemctl status gitlab-runner

   *Скриншоты проверки:*
   ![Скриншот 3](images/03.png)

---

## Part 2. Сборка проекта

1. **Конфигурация файла .gitlab-ci.yml**В корне репозитория создаём файл _gitlab-ci.yml_, который описывает этап сборки, тестирования и деплоя.

   Пример секции сборки:

   ```yaml
   stages:
     - build

   building:
   stage: build
   tags:
      - build
   script:
      - cd src/cat
      - make s21_cat
      - cd ../grep
      - make s21_grep
   artifacts:
      paths:
         - src/cat/s21_cat
         - src/grep/s21_grep
      expire_in: 30 days
   ```

   Здесь используется Makefile для сборки исполняемых файлов.

   *Редактор кода с .gitlab-ci.yml:*![Скриншот 4](images/04.png)
2. **Запуск пайплайна**
   После пуша изменений запускаем пайплайн, и GitLab Runner начинает сборку проекта.

   *Скриншот успешной сборки:*

   ![Скриншот 10](images/10.png)
   
   ![Скриншот 5](images/05.png)

---

## Part 3. Тест кодстайла

1. **Добавление этапа проверки кодстайла**В .gitlab-ci.yml добавляем новый stage для проверки кодстайла.

   Секция для проверки кодстайла:

      ```yaml
      stages:
      - style
   script:
      - cd src/cat
      - clang-format --Werror -n --style=Google *.c
      - cd ../grep
      - clang-format --Werror -n --style=Google *.c

      ```
   Если кодстайл не соответствует правилам, пайплайн завершается с ошибкой.
   
2. **Проверка работы**
   После пуша изменений в репозиторий раннер выполнит этот этап. При ошибке вывод утилиты будет показан в логе пайплайна.

   *Скриншоты проверки кодстайла (ошибка и успешный результат):*
   ![Скриншот 6](images/06.png)
   ![Скриншот 7](images/07.png)

---


## Part 4. Интеграционные тесты

1. **Добавление этапа интеграционных тестов**В .gitlab-ci.yml добавляем stage для интеграционных тестов, который запускается после успешной сборки и проверки кодстайла.

   Пример секции для интеграционных тестов:

      ```yaml
      stages:
         - test

      integration_tests:
      stage: test
      tags:
         - test
      script:
         - cd src/cat
         - make test
         - cd ../grep
         - make test
      when: on_success
      ```

2. **Проверка работы тестов**
   В случае успешного прохождения тестов пайплайн продолжается. Если тесты не проходят – пайплайн завершается с ошибкой.

   У нас всё ок, тесты проходят.

   *Скриншоты интеграционных тестов:*
   ![Скриншот 8](images/08.png)
   ![Скриншот 9](images/09.png)

---


## Part 5. Этап деплоя

1. **Подготовка целевой машины**

В качестве целевой машины для деплоя выступает изолированное окружение с развёрнутым SSH-сервером и конфигурацией, имитирующей вторую виртуальную машину (в рамках одной WSL-сессии). Данный подход позволяет использовать `ssh` и `scp` как в задании, при этом упрощая инфраструктуру.

На "продакшн"-машине (в том же окружении) были выполнены следующие действия:

- Установлен SSH-сервер:
  ```bash
  sudo apt install openssh-server -y
  sudo service ssh start
  ```

- Настроен доступ по SSH без пароля:
  ```bash
  sudo su - gitlab-runner
  ssh-keygen -t rsa -b 2048
  ssh-copy-id zelenn@127.0.0.1
  ```

- Открыта директория для записи артефактов:
  ```bash
  sudo chmod 777 /usr/local/bin
  ```

2. **Создание скрипта деплоя**

Создан скрипт `deploy.sh`, отвечающий за копирование артефактов на "продакшн"-машину через `scp`:

```bash
#!/bin/bash

PROD_USER="zelenn"
PROD_HOST="127.0.0.1"
DEST_DIR="/usr/local/bin"
ARTIFACTS_CAT="src/cat/s21_cat"
ARTIFACTS_GREP="src/grep/s21_grep"

scp $ARTIFACTS_CAT ${PROD_USER}@${PROD_HOST}:${DEST_DIR}
scp $ARTIFACTS_GREP ${PROD_USER}@${PROD_HOST}:${DEST_DIR}

if [ $? -eq 0 ]; then
  echo "[INFO] Deployment successful"
else
  echo "[ERROR] Deployment failed"
  exit 1
fi
```

3. **Добавление этапа деплоя в `.gitlab-ci.yml`**

В `.gitlab-ci.yml` добавлен ручной этап `deploy_job`, который запускается после успешной сборки и тестирования:

```yaml
deploy_job:
  stage: deploy
  tags:
    - deploy  
  script:
    - cd src
    - chmod +x deploy.sh
    - ./deploy.sh
  when: manual
```

Скрипт возвращает код завершения `1` при ошибке, что приводит к остановке пайплайна.

Убедимся, что таски выполняются:

![Скриншот 11](images/11.png)

![Скриншот 12](images/12.png)

4. **Результат**

После выполнения этапа деплоя файлы `s21_cat` и `s21_grep` автоматически копируются в `/usr/local/bin`, откуда они могут быть запущены как CLI-инструменты.

![Скриншот 13](images/13.png)

---

## Part 6. Дополнительно. Уведомления через Telegram

1. **Создание Telegram-бота**

Для отправки уведомлений о статусе пайплайна создаём Telegram-бота с помощью [@BotFather](https://t.me/BotFather).

- Используем команду `/newbot`
- Задаём имя и username бота (`orphanfu DO6 CI/CD`)
- В ответ получаем **токен доступа**, который используется в `notify.sh`

**Важно:** перед тем как бот сможет отправить сообщение, **надо сначала написать ему в Telegram (любое сообщение)**.  
Без этого Telegram API будет возвращать ошибку `chat not found`.

*Скриншот создания бота:*

![Скриншот 14](images/14.png)

---

2. **Получение chat_id**

- Переходим к [@userinfobot](https://t.me/userinfobot)
- В ответ получаем свой `chat_id`
---

3. **Настройка скрипта уведомлений**

Создаём файл `notify.sh`.

```bash
#!/bin/bash

TOKEN="8002222641:AAHcnaOQr07XgffLW4t4xhDIfP7YKiaGlEU"
CHAT_ID="1855220741"
STATUS="$1"

MESSAGE="🚀 CI/CD pipeline завершился. Статус: ${STATUS}"

curl -s -X POST "https://api.telegram.org/bot${TOKEN}/sendMessage" \
  -d chat_id=${CHAT_ID} \
  -d text="${MESSAGE}"
```

Не забываем дать скрипту права на выполнение:

```bash
chmod +x notify.sh
```

---

4. **Добавление этапа уведомлений в `.gitlab-ci.yml`**

В конец пайплайна добавляется job `notify_job`, который будет исполняться **всегда**, независимо от успеха/ошибки:

```yaml
notify_job:
  stage: notify
  tags:
    - notify
  script:
    - cd src
    - chmod +x notify.sh
    - ./notify.sh $CI_JOB_STATUS
  when: always
```

> Переменная `$CI_JOB_STATUS` автоматически передаёт текущий результат пайплайна (`success`, `failed`, и т.д.)

---

5. **Результат**

После запуска пайплайна получили уведомление от Telegram-бота с краткой информацией о статусе.

*Скриншот проходящих билдов:*

![Скриншот 16](images/16.png)

*Скриншоты уведомлений в Telegram:*

![Скриншот 15](images/15.png)

---
