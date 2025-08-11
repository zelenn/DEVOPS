FROM debian:stable-slim

RUN apt-get update && apt-get install -y \
    gcc \
    libfcgi-dev \
    spawn-fcgi \
    nginx && \
    apt-get clean && rm -rf /var/lib/apt/lists/* && \
    useradd -m -s /bin/bash appuser

COPY server.c /app/server.c
WORKDIR /app
RUN gcc -o server server.c -lfcgi

COPY ./nginx/nginx.conf /etc/nginx/nginx.conf

RUN mkdir -p /var/lib/nginx/body /var/log/nginx /run/nginx && \
    chown -R appuser:appuser /var/lib/nginx /var/log/nginx /run/nginx

RUN chmod u-s /usr/bin/su && \
    chmod u-s /usr/bin/mount && \
    chmod u-s /usr/bin/gpasswd && \
    chmod g-s /usr/bin/chage && \
    chmod g-s /usr/sbin/unix_chkpwd && \
    chmod g-s /usr/bin/expiry && \
    chmod u-s /usr/bin/chfn && \
    chmod u-s /usr/bin/chsh && \
    chmod u-s /usr/bin/passwd && \
    chmod u-s /usr/bin/newgrp && \
    chmod u-s /usr/bin/umount && \
    chmod g-s /usr/bin/wall

USER appuser

EXPOSE 8080 81

HEALTHCHECK CMD curl --fail http://localhost:81/status || exit 1

CMD spawn-fcgi -p 8080 /app/server && exec nginx -g "daemon off; pid /tmp/nginx.pid;"

