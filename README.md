```
exec sh

cp /storage/reg-ru-ddns.env /opt/etc
cat /opt/etc/reg-ru-ddns.env

cp /storage/reg-ru-ddns.sh /opt/bin && chmod +x /opt/bin/reg-ru-ddns.sh && /opt/bin/reg-ru-ddns.sh
cat /opt/bin/reg-ru-ddns.sh
```

### cron:
```
opkg install cron
/opt/etc/init.d/S10cron enable
/opt/etc/init.d/S10cron start
ps | grep -E "cron"
echo '*/5 * * * * root /opt/bin/reg-ru-ddns.sh >> /opt/var/log/reg-ru-ddns.log 2>&1' >> /opt/etc/crontab
/opt/etc/init.d/S10cron restart
```
```
cat /opt/var/log/reg-ru-ddns.log

rm /opt/var/run/reg-ru-ddns.last
cat /opt/var/run/reg-ru-ddns.last

curl -sS -o /dev/null -w 'local=%{local_ip} remote=%{remote_ip} code=%{http_code}\n' https://api.reg.ru/

curl -s -X POST "https://api.telegram.org/bot$TOKEN/sendMessage" -d "chat_id=$CHAT_ID&text=Привет из curl" >/dev/null
```
