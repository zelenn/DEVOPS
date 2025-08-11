FROM debian:stable-slim

RUN apt-get update && apt-get install -y \
    gcc \
    libfcgi-dev \
    spawn-fcgi \
    nginx && \
    rm -rf /var/lib/apt/lists/*

COPY server.c /usr/src/server.c
WORKDIR /usr/src
RUN gcc -o server server.c -lfcgi

COPY ./nginx/nginx.conf /etc/nginx/nginx.conf

EXPOSE 8080 81

CMD spawn-fcgi -p 8080 /usr/src/server && nginx -g "daemon off;"
