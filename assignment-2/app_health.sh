#!/bin/bash

# Application Health Checker

APP_URL="${1:-http://localhost:4499}"
LOG_FILE="$HOME/assignment-2/app_health.log"
TIMEOUT=10

echo "======================================"
echo "       APPLICATION HEALTH CHECK"
echo "======================================"

HTTP_CODE=$(curl -s -o /dev/null \
    -w "%{http_code}" \
    --connect-timeout "$TIMEOUT" \
    --max-time "$TIMEOUT" \
    "$APP_URL")

CURL_STATUS=$?

if [ "$CURL_STATUS" -eq 0 ] && [[ "$HTTP_CODE" =~ ^2[0-9][0-9]$ ]]; then
    STATUS="UP"
    MESSAGE="Application is functioning correctly."
else
    STATUS="DOWN"
    MESSAGE="Application is unavailable or not responding."
fi

echo "Application URL : $APP_URL"
echo "HTTP Status Code: ${HTTP_CODE:-000}"
echo "Application Status: $STATUS"
echo "Message: $MESSAGE"

{
    echo "===== $(date) ====="
    echo "URL: $APP_URL"
    echo "HTTP Status Code: ${HTTP_CODE:-000}"
    echo "Status: $STATUS"
    echo "Message: $MESSAGE"
    echo "======================================"
} | tee -a "$LOG_FILE"
