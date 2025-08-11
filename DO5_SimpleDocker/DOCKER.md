## Часть 1. Готовый докер

1. **Загрузка официального образа nginx.**  
   - Запустим команду:
     ```bash
     docker pull nginx
     ```
     Это позволяет выкачать официальный образ nginx с Docker Hub.
![pull nginx](images/1.1.png)


2. **Проверка наличия образа.**  
   - Выполним команду:
     ```bash
     docker images
     ```
     и убедимся, что образ присутствует. Скриншот команды и её вывода добавим в отчёт.
![docker images](images/1.2.png)

3. **Запуск контейнера из образа.**  
   - Запустим контейнер в фоновом режиме:
     ```bash
     docker run -d nginx
     ```
   - Проверим запущенные контейнеры:
     ```bash
     docker ps
     ```
![1.3](images/1.3.png)

4. **Получение информации о контейнере.**  
   - Получим подробную информацию о контейнере:
     ```bash
     docker inspect <container_id>
     ```

    _Вывод docker inspect:_
    ![вывод](images/1.3.png)

    Из полученного вывода:
     - Размер контейнера = **67108864**;
    _Можно узнать командой_ `docker inspect d0806ec56c7c -f '{{ .HostConfig.ShmSize }}'`
    ![ShmSize](images/1.4.3.png)
     - Список замапленных портов - **"80/tcp": null**
     - IP-адрес контейнера - **172.17.0.3**.  
    ![ports and IP](images/1.4.2.png)

5. **Остановка контейнера.**  
   - Остановим контейнер командой:
     ```bash
     docker stop <container_id>
     ```
   - Убедимся, что контейнер остановлен:
     ```bash
     docker ps
     ```
    ![docker stop](images/1.5.png)

6. **Запуск контейнера с пробросом портов.**  
   - Запустим контейнер с маппингом портов 80 и 443:
     ```bash
     docker run -d -p 80:80 -p 443:443 nginx
     ```
    ![mapping](images/1.6.1.png)

   - Проверим работу, открыв в браузере [http://localhost:80](http://localhost:80). 

    ![page](images/1.6.2.png)


7. **Перезапуск контейнера.**  
   - Перезапустим контейнер командой:
     ```bash
     docker restart <container_id>
     ```
   - После перезапуска снова убедимся в его работе (например, с помощью `docker ps`).

    ![page](images/1.7.png)
---

## Часть 2. Операции с контейнером

1. **Чтение конфигурационного файла внутри контейнера.**  
   - С помощью команды:
     ```bash
     docker exec <container_id> cat /etc/nginx/nginx.conf
     ```
     прочитаем исходную конфигурацию nginx. 

    ![conf](images/2.1.png)

2. **Создание локального файла nginx.conf.**  
   - Создадим на локальной машине файл `nginx.conf` и внесём в него следующие изменения для настройки страницы статуса:
     ```nginx
     events { }
     http {
         server {
             listen 80;
             location / {
                 root /usr/share/nginx/html;
                 index index.html index.htm;
             }
             location /status {
                 stub_status;
                 access_log off;
             }
         }
     }
     ```

    ![Конфигурация nginx для /status](images/2.2.png)

3. **Копирование файла внутрь контейнера.**  
   - Скопируем локальный файл в контейнер:
     ```bash
     docker cp nginx.conf <container_id>:/etc/nginx/nginx.conf
     ```
    ![copy](images/2.3.png)

4. **Перезагрузка nginx внутри контейнера.**  
   - Выполним перезагрузку конфигурации nginx:
     ```bash
     docker exec <container_id> nginx -s reload
     ```
    ![reload](images/2.4.png)

5. **Проверка страницы статуса.**  
   - Откроем в браузере [http://localhost:80/status](http://localhost:80/status) и убедимся, что отображается страница со статусом сервера nginx. Сделаем соответствующий скриншот.
    ![checkup](images/2.5.png)

6. **Экспорт контейнера в файл.**  
   - Экспортируем контейнер:
     ```bash
     docker export <container_id> > container.tar
     ```
    ![export](images/2.6.png)
   - Файл `container.tar` будет приложен к отчёту как результат работы.

7. **Удаление контейнера и образа.**  
   - Остановим контейнер:
     ```bash
     docker stop <container_id>
     ```
   - Удалим образ (после остановки контейнера):
     ```bash
     docker rmi nginx
     ```
   - Затем удалим остановленный контейнер:
     ```bash
     docker rm <container_id>
     ```
    ![removin](images/2.7.png)

8. **Импорт контейнера из файла.**  
   - Импортируем контейнер обратно:
     ```bash
     docker import container.tar new_nginx
     ```
    ![import](images/2.8.1.png)

   - Запустим импортированный контейнер:
     ```bash
     docker run -d -p 80:80 new_nginx
     ```
   - Проверим работу, открыв [http://localhost:80/status](http://localhost:80/status) и добавим скриншоты команд и вывода в отчёт.
    ![checkup](images/2.8.2.png)

---

## Часть 3. Мини веб-сервер

1. **Разработка мини-сервера на C с FastCGI.**  
   - Создадим исходный файл `server.c` со следующим кодом:
     ```c
        #include "fcgiapp.h"
        #include <stdlib.h>

        int main(void) {
            FCGX_Init();
            FCGX_Request req;
            FCGX_InitRequest(&req, 0, 0);

            while (FCGX_Accept_r(&req) >= 0) {
                FCGX_FPrintF(req.out, "Content-Type: text/html\r\n\r\n");
                FCGX_FPrintF(req.out, "<html><head><title>Hello</title></head>"
                                    "<body><h1>Hello World!</h1></body></html>");
                FCGX_Finish_r(&req);
            }
            return 0;
        }
        ```
![sercer](images/3.1.png)

2. **Компиляция сервера.**  
   - Выполним компиляцию:
     ```bash
     gcc -o server server.c -lfcgi
     ```
    ![compilation](images/3.2.png)

3. **Запуск сервера.**  
   - Запустим сервер через *spawn-fcgi*.
     ```bash
     spawn-fcgi -p 8080 ./server
     ```

4. **Настройка nginx для проксирования запросов.**  
   - Создадим файл `nginx.conf` со следующей конфигурацией для проксирования запросов с порта 81 на сервер, работающий на порту 8080:
     ```nginx
     events { }
     http {
         server {
             listen 81;
             location / {
                 fastcgi_pass 127.0.0.1:8080;
                 include /etc/nginx/fastcgi_params;
             }
         }
     }
     ```
    ![nginx.conf contents](images/3.4.png)

   - Файл разместим по пути `./nginx/nginx.conf`.

5. **Проверка работы мини-сервера.**  
   - Запустим nginx с данной конфигурацией и проверим в браузере [http://localhost:81](http://localhost:81), что отображается страница «Hello World!». 
    ![page](images/3.5.png)


_Бонус:_
    Если докер завалился мы можем увидеть это командой `docker ps -a`, а `docker logs <container_id>` поможет выявить причину падения. 


---

## Часть 4. Свой докер

1. **Создание Dockerfile для сборки образа.**  
   - Подготовим файл `Dockerfile`, в котором сведём в один слой установку необходимых зависимостей, сборку мини-сервера и настройку nginx.
     ```dockerfile
     FROM debian:stable-slim

     # установка зависимостей
     RUN apt-get update && apt-get install -y \
           gcc \
           libfcgi-dev \
           spawn-fcgi \
           nginx && \
         rm -rf /var/lib/apt/lists/*

     # копирование исходного кода мини-сервера и его сборка
     COPY server.c /usr/src/server.c
     WORKDIR /usr/src
     RUN gcc -o server server.c -lfcgi

     # еопирование конфига nginx
     COPY ./nginx/nginx.conf /etc/nginx/nginx.conf

     EXPOSE 8080 81

     # запуск spawn-fcgi для мини-сервера и запуск nginx
     CMD spawn-fcgi -p 8080 /usr/src/server && nginx -g "daemon off;"
     ```

2. **Сборка образа.**  
   - Соберём образ командой:
     ```bash
     docker build -t my_custom_server .
     ```
   - Проверим наличие образа:
     ```bash
     docker images
     ```
![собираем](images/4.2.png)

3. **Запуск контейнера с маппингом портов и томом для конфигурации.**  
   - Запустим контейнер с пробросом порта 81 контейнера на порт 80 локальной машины и с монтированием локальной папки с конфигурацией:
     ```bash
     docker run -d -p 80:81 -v $(pwd)/nginx:/etc/nginx my_custom_server
     ```
   - Проверим, что страница мини-сервера отображается в браузере по [http://localhost:80](http://localhost:80).

![all cool](images/4.3.png)

4. **Обновление конфигурации для /status.**  
   - Допишем в `./nginx/nginx.conf` настройку для проксирования страницы `/status` с использованием модуля **ngx_http_stub_status_module**:
     ```nginx
     location /status {
         stub_status;
         access_log off;
     }
     ```
![ngnx contents](images/4.4.1.png)

   - После сохранения изменений перезапустим контейнер:
     ```bash
     docker restart <container_id>
     ```
   - Проверим доступность страницы [http://localhost:80/status](http://localhost:80/status)

![страница доступна](images/4.4.2.png)

---

## Часть 5. Проверка образа с помощью Dockle

1. **Сканирование образа.**

- Выполнили проверку собранного образа `my_custom_server` с помощью утилиты **dockle**
  ```bash
  dockle my_custom_server
  ```

- В результате были выявлены следующие предупреждения и информационные сообщения:

![warnings](images/5.1.png)

---

2. **Исправления и повторная проверка.**

- Внесены изменения в `Dockerfile`:
  - Добавлен пользователь `appuser`, переход на него через `USER`.
  - Заменён тег с `latest` на `my_custom_server:v1.0`.
  - Добавлена инструкция `HEALTHCHECK`.
  - Очищен кэш apt (`apt-get clean`).

  Cодержимое Dockerfile:
![Dockerfile изменённый](images/5.2.0.png)

- Образ пересобираем:
  ```bash
  export DOCKER_CONTENT_TRUST=1
  docker build -t my_custom_server:v1.0 .
  ```

![пересобираем](images/5.2.1.png)

- Повторный запуск `dockle`:
  ```bash
  dockle my_custom_server:v1.0
  ```
![запускаем](images/5.2.2.png)

Вывод пуст, ошибок и предупреждений нет.

На порте 80 localhost выводится **"Hello, World!"**

![localhost:80](images/5.2.3.png)

---

## Часть 6. Базовый Docker Compose

1. **Создание файла docker-compose.yml.**  
   - Подготовим файл `docker-compose.yml` для развёртывания проекта, состоящего из двух контейнеров:
     - Контейнер с нашим сервером из части 5 будет работать во внутренней сети (без маппинга портов на хост).
     - Контейнер с nginx, который будет проксировать запросы с порта 8080 второго контейнера на порт 80 хоста.
     
     ```yaml
        version: '3'

        services:
        app:
            image: my_custom_server:v1.0
            container_name: my_custom_server
            networks:
            - internal_net
            expose:
            - "81"

        proxy:
            image: nginx:latest
            container_name: proxy_nginx
            volumes:
            - ./proxy.conf:/etc/nginx/nginx.conf:ro
            ports:
            - "80:8080"
            networks:
            - internal_net
            depends_on:
            - app
            command: ["nginx", "-g", "daemon off;"]

        networks:
        internal_net:
            driver: bridge

     ```

2. **Прокси.**  
   - Cоздаём отдельный файл `proxy.conf`, который настроен как обратный прокси.

     ```
        events {}

        http {
            upstream app_server {
                server my_custom_server:81;
            }

            server {
                listen 8080;

                location / {
                    proxy_pass http://app_server;
                }

                location /status {
                    proxy_pass http://app_server/status;
                }
            }
        }

     ```

3. **Сборка и запуск проекта через Docker Compose.**  
   - Выполним команды:
     ```bash
docker-compose down
docker-compose build
docker-compose up -d
     ```
![пересобираем](images/6.3.1.png)

   - Проверим в браузере [http://localhost:80](http://localhost:80), должен отдавать страницу «Hello World!», [http://localhost:80/status](http://localhost:80/status) должен показывать статус nginx.

![пересобираем](images/6.3.2.png)

---
