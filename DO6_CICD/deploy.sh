#!/bin/bash

PROD_USER="zelenn"
PROD_HOST="127.0.0.1"
DEST_DIR="/usr/local/bin"
ARTIFACTS_CAT="src/cat/s21_cat"
ARTIFACTS_GREP="src/grep/s21_grep"

scp $ARTIFACTS_CAT $PROD_USER@$PROD_HOST:$DEST_DIR
scp $ARTIFACTS_GREP $PROD_USER@$PROD_HOST:$DEST_DIR

if [ $? -eq 0 ]; then
  echo "[INFO] Deployment successful"
else
  echo "[ERROR] Deployment failed"
  exit 1
fi
