#!/bin/sh
PATH=/opt/bin:/opt/sbin:/bin:/sbin:/usr/bin:/usr/sbin

ENV=/opt/etc/reg-ru-ddns.env
# shellcheck source=/opt/etc/reg-ru-ddns.env
[ -r "$ENV" ] && . "$ENV" || { echo "[ddns] Нет файла $ENV"; exit 1; }

: "${USERNAME:?Нужен USERNAME}"
: "${PASSWORD:?Нужен PASSWORD}"
: "${DOMAIN:?Нужен DOMAIN}"
: "${SUBDOMAINS:?Нужен SUBDOMAINS}"
TTL="${TTL:-300}"

DATE=$(date)
LOG_TAG="[DDNS $DATE] "
STATE_DIR="/opt/var/run"
STATE_FILE="$STATE_DIR/reg-ru-ddns.last"
mkdir -p "$STATE_DIR"
get_ip() {
curl -fsS https://api.ipify.org || curl -fsS https://ifconfig.me || curl -fsS https://checkip.amazonaws.com
}

TG_API="https://api.telegram.org/bot$TOKEN/sendMessage"
TG_DATA="chat_id=$CHAT_ID&text=$LOG_TAG"

PUBLIC_IP="$(get_ip)" || { curl -s -X POST "$TG_API" -d "$TG_DATA Не удалось определить внешний IP" >/dev/null; exit 1; }
# PUBLIC_IP="$(get_ip)" || { echo "$LOG_TAG Не удалось определить внешний IP"; exit 1; }
# echo "$LOG_TAG IP: $PUBLIC_IP"

# Если IP не изменился — выходим
if [ -f "$STATE_FILE" ]; then
  LAST_IP="$(cat "$STATE_FILE" 2>/dev/null || true)"
  if [ "$LAST_IP" = "$PUBLIC_IP" ]; then
#    curl -s -X POST "$TG_API" -d "$TG_DATA IP не изменился ($PUBLIC_IP) — обновление не требуется" >/dev/null
    echo "$LOG_TAG IP не изменился ($PUBLIC_IP) — обновление не требуется"
    exit 0
  fi
fi

# curl -s https://api.ipify.org; echo
# curl -sS -o /dev/null -w 'local=%{local_ip} remote=%{remote_ip} code=%{http_code}\n' https://api.reg.ru/

DOMAINS=$(printf 'input_data={"domains":[{"dname":"%s"}]' "$DOMAIN")
AUTH=$(printf '"username":"%s","password":"%s"}&input_format=json' "$USERNAME" "$PASSWORD")

DATA=$(printf '%s,%s' "$DOMAINS" "$AUTH")
RESP=$(curl -s -X POST -H 'Content-Type: application/x-www-form-urlencoded' -d "$DATA" 'https://api.reg.ru/api/regru2/zone/clear')
RESULT="$(echo "$RESP" | jq -r '.result')"
if [ "$RESULT" = "error" ]; then
  ERROR_TEXT=$(echo "$RESP" | jq -r '.error_text')
  curl -s -X POST "$TG_API" -d "$TG_DATA Попытка ZONE/CLEAR - API error: $ERROR_TEXT" >/dev/null
#  echo "$LOG_TAG Попытка ZONE/CLEAR - API error: $ERROR_TEXT"
  exit 1
fi

echo "$SUBDOMAINS" | tr ',' '\n' | while read -r subdomain; do
#  echo "SUBDOMAIN: \"subdomain\""
  DATA=$(printf '%s,"subdomain":"%s","ipaddr":"%s",%s' "$DOMAINS" "$subdomain" "$PUBLIC_IP" "$AUTH")
  RESP=$(curl -s -X POST -H 'Content-Type: application/x-www-form-urlencoded' -d "$DATA" 'https://api.reg.ru/api/regru2/zone/add_alias')
  RESULT="$(echo "$RESP" | jq -r '.result')"
  if [ "$RESULT" = "error" ]; then
    ERROR_TEXT=$(echo "$RESP" | jq -r '.error_text')
    curl -s -X POST "$TG_API" -d "$TG_DATA Попытка ZONE/ADD_ALIAS $subdomain - API error: $ERROR_TEXT" >/dev/null
#    echo "$LOG_TAG Попытка ZONE/ADD_ALIAS $subdomain - API error: $ERROR_TEXT"
    exit 1
  fi
done

echo "$A_SUBDOMAINS" | tr ';' '\n' | while IFS=',' read -r subdomain ipaddr; do
  DATA=$(printf '%s,"subdomain":"%s","ipaddr":"%s",%s' "$DOMAINS" "$subdomain" "$ipaddr" "$AUTH")
  RESP=$(curl -s -X POST -H 'Content-Type: application/x-www-form-urlencoded' -d "$DATA" 'https://api.reg.ru/api/regru2/zone/add_alias')
  RESULT="$(echo "$RESP" | jq -r '.result')"
  if [ "$RESULT" = "error" ]; then
    ERROR_TEXT=$(echo "$RESP" | jq -r '.error_text')
    curl -s -X POST "$TG_API" -d "$TG_DATA Попытка ZONE/ADD_ALIAS $subdomain:$ipaddr - API error: $ERROR_TEXT" >/dev/null
    exit 1
  fi
done

curl -s -X POST "$TG_API" -d "$TG_DATA IP успешно сменён на $PUBLIC_IP" >/dev/null
echo "$PUBLIC_IP" > "$STATE_FILE"
