## **Основные Docker команды**

| Описание                            | Команда                                                    |
|--------------------------------------|------------------------------------------------------------|
| Скачать образ nginx                  | `docker pull nginx`                                        |
| Показать список образов              | `docker images`                                            |
| Запустить контейнер из образа        | `docker run -d nginx`                                      |
| Запустить с пробросом портов         | `docker run -d -p 80:80 -p 443:443 nginx`                  |
| Список работающих контейнеров        | `docker ps`                                                |
| Все контейнеры (в т.ч. остановленные)| `docker ps -a`                                             |
| Остановить контейнер                 | `docker stop <container_id>`                               |
| Удалить контейнер                    | `docker rm <container_id>`                                 |
| Удалить образ                        | `docker rmi <image_id>`                                    |
| Посмотреть IP и порты                | `docker inspect <container_id>`                            |
| Посмотреть логи контейнера           | `docker logs <container_id>`                               |
| Выполнить команду внутри контейнера  | `docker exec -it <container_id> <команда>`                 |
| Скопировать файл в контейнер         | `docker cp file <container_id>:/path/to/dest`             |
| Экспорт контейнера                   | `docker export <container_id> > container.tar`             |
| Импорт контейнера                    | `docker import container.tar new_nginx`                    |

---

## **Dockerfile (написать и собрать)**

| Описание                            | Команда                                                    |
|--------------------------------------|------------------------------------------------------------|
| Собрать образ по Dockerfile          | `docker build -t my_custom_server .`                       |
| Собрать образ с тегом                | `docker build -t my_custom_server:v1.0 .`                  |

---

## **Docker Compose**

| Описание                            | Команда                                                    |
|--------------------------------------|------------------------------------------------------------|
| Собрать образы                       | `docker-compose build`                                     |
| Собрать начисто                      | `docker-compose build --no-cache`                          |
| Поднять все контейнеры               | `docker-compose up -d`                                     |
| Остановить все контейнеры            | `docker-compose down`                                      |
| Удалить volume + сеть                | `docker-compose down -v`                                   |
| Перезапустить один контейнер         | `docker-compose restart <имя>`                             |

---

## **FastCGI и сервер**

| Описание                            | Команда                                                    |
|--------------------------------------|------------------------------------------------------------|
| Компилировать mini-server на C       | `gcc -o server server.c -lfcgi`                            |
| Запустить сервер напрямую            | `./server`                                                 |
| Запустить через spawn-fcgi           | `spawn-fcgi -p 8080 ./server`                              |
| Запустить с логами в консоль         | `spawn-fcgi -n -p 8080 ./server`                           |
| Проверить, слушает ли порт 8080      | `sudo lsof -i :8080`                                       |

---

## **nginx команды**

| Описание                            | Команда                                                    |
|--------------------------------------|------------------------------------------------------------|
| Проверить nginx.conf                 | `nginx -t`                                                 |
| Перезапустить nginx внутри контейнера| `docker exec <container> nginx -s reload`                  |
| Запустить nginx с кастомным конфигом | `sudo nginx -c $(pwd)/nginx/nginx.conf`                   |
| Остановить локальный nginx           | `sudo pkill nginx` или `sudo nginx -s stop`               |
| Проверить, что nginx слушает порт    | `sudo lsof -i :80`                                         |
| Проверить статус страницы            | Открыть `http://localhost/status`                         |

---

## **Dockle (проверка безопасности)**

| Описание                            | Команда                                                    |
|--------------------------------------|------------------------------------------------------------|
| Проверить образ                      | `dockle my_custom_server`                                  |
| Проверить образ с версией            | `dockle my_custom_server:v1.0`                             |
| Убрать предупреждение о latest       | → не использовать тег `latest`                             |
| Убрать setuid/setgid                 | `chmod u-s /usr/bin/...`, `chmod g-s /usr/bin/...` в Dockerfile |
| Добавить HEALTHCHECK                | `HEALTHCHECK CMD curl --fail http://localhost:81/status`   |
| Установить доверие при сборке        | `export DOCKER_CONTENT_TRUST=1`                            |
