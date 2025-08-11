#!/bin/bash

TOKEN="*************************"
CHAT_ID="****"
STATUS="$1"

MESSAGE="🚀 CI/CD pipeline завершился. Статус: ${STATUS}"

curl -s -X POST "https://api.telegram.org/bot${TOKEN}/sendMessage" \
  -d chat_id=${CHAT_ID} \
  -d text="${MESSAGE}"
