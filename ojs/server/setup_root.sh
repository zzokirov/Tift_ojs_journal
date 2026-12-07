#!/usr/bin/env bash
# OJS 3.5 uchun serverni tayyorlash — FAQAT sudo talab qiladigan qismlar.
# Ishga tushirish (serverda):  sudo bash setup_root.sh
# Qayta ishga tushirish xavfsiz (idempotent). Hozirgi Django sayt to'xtatilmaydi.
#
# Nima qiladi:
#   1. PHP 8.3 (ondrej/php PPA) va OJS uchun kengaytmalarni o'rnatadi
#   2. PostgreSQL'da "ojs" foydalanuvchisi va bazasini yaratadi
#      (parol tasodifiy, faqat /home/devuser/.ojs_db_password faylida, 600 huquq)
#   3. devuser nomidan ishlaydigan alohida php-fpm pool (/run/php/ojs.sock)
#   4. nginx: architect-edu.tift.uz -> OJS (journal.tift.uz eski saytda qoladi)
set -euo pipefail

DOMAIN="${DOMAIN:-architect-edu.tift.uz}"
APP_USER="${APP_USER:-devuser}"
OJS_DIR="/home/$APP_USER/apps/ojs"
FILES_DIR="/home/$APP_USER/ojs-files"
PHPV=8.3

[ "$(id -u)" -eq 0 ] || { echo "sudo bilan ishga tushiring: sudo bash $0"; exit 1; }

# Boshqa apt jarayoni (masalan, avtomatik yangilanish) tugashini kutamiz
wait_apt() {
    local n=0
    while pgrep -x apt-get >/dev/null || pgrep -x apt >/dev/null || pgrep -x dpkg >/dev/null; do
        [ $n -eq 0 ] && echo "Boshqa apt jarayoni ishlayapti, tugashini kutyapman..."
        n=$((n+1)); [ $n -gt 120 ] && { echo "apt 10 daqiqadan beri band. Keyinroq qayta urinib ko'ring."; exit 1; }
        sleep 5
    done
}
APT="apt-get -o DPkg::Lock::Timeout=600"

echo "== 1. PHP $PHPV"
wait_apt
if ! ls /etc/apt/sources.list.d/ 2>/dev/null | grep -q ondrej; then
    $APT update -q
    $APT install -y -q software-properties-common
    add-apt-repository -y -n ppa:ondrej/php
fi
wait_apt
$APT update -q
wait_apt
$APT install -y -q php$PHPV-fpm php$PHPV-cli php$PHPV-pgsql php$PHPV-mbstring php$PHPV-xml \
    php$PHPV-intl php$PHPV-gd php$PHPV-zip php$PHPV-curl php$PHPV-bcmath unzip
php$PHPV -v | head -1

echo "== 2. PostgreSQL: ojs bazasi"
PWFILE="/home/$APP_USER/.ojs_db_password"
if [ ! -s "$PWFILE" ]; then
    head -c 24 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 28 > "$PWFILE"
fi
chown "$APP_USER:$APP_USER" "$PWFILE"; chmod 600 "$PWFILE"
DBPASS="$(cat "$PWFILE")"
sudo -u postgres psql -v ON_ERROR_STOP=1 -q <<SQL
DO \$\$ BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'ojs') THEN
    CREATE ROLE ojs LOGIN PASSWORD '$DBPASS';
  ELSE
    ALTER ROLE ojs WITH LOGIN PASSWORD '$DBPASS';
  END IF;
END \$\$;
SQL
if ! sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='ojs'" | grep -q 1; then
    sudo -u postgres createdb -O ojs -E UTF8 -T template0 ojs
fi
echo "baza: ojs / foydalanuvchi: ojs / parol: $PWFILE faylida"

echo "== 3. Papkalar va php-fpm pool"
# nginx qaysi foydalanuvchi nomidan ishlaydi (nginx.org paketida "nginx", Ubuntu paketida "www-data")
WEB_USER=$(awk '/^[[:space:]]*user[[:space:]]/{gsub(";","",$2); print $2; exit}' /etc/nginx/nginx.conf)
WEB_USER=${WEB_USER:-www-data}
echo "nginx foydalanuvchisi: $WEB_USER"
install -d -o "$APP_USER" -g "$WEB_USER" -m 2750 "$OJS_DIR"
install -d -o "$APP_USER" -g "$APP_USER" -m 700 "$FILES_DIR"
cat > /etc/php/$PHPV/fpm/pool.d/ojs.conf <<POOL
[ojs]
user = $APP_USER
group = $APP_USER
listen = /run/php/ojs.sock
listen.owner = $WEB_USER
listen.group = $WEB_USER
listen.mode = 0660
pm = dynamic
pm.max_children = 8
pm.start_servers = 2
pm.min_spare_servers = 1
pm.max_spare_servers = 3
php_admin_value[upload_max_filesize] = 64M
php_admin_value[post_max_size] = 64M
php_admin_value[memory_limit] = 512M
php_admin_value[max_execution_time] = 300
POOL
systemctl enable --now php$PHPV-fpm
systemctl reload php$PHPV-fpm

echo "== 4. nginx"
TS=$(date +%Y%m%d_%H%M%S)
OLD=/etc/nginx/conf.d/tift-journal.conf
cp -a "$OLD" "/root/tift-journal.conf.bak.$TS"
# Eski sayt blokidan architect-edu nomini olib tashlaymiz (journal.tift.uz o'zgarmaydi)
sed -i -E "/server_name/ s/[[:space:]]+${DOMAIN//./\\.}//g" "$OLD"
# Eski blok asosiy saytni aniq nomi bilan qabul qilishi shart: aks holda u faqat
# "yagona blok" bo'lgani uchun ishlagan bo'ladi va yangi blok qo'shilgach so'rovlar OJS'ga ketadi.
MAIN_DOMAIN="${MAIN_DOMAIN:-journal.tift.uz}"
sed -i -E "/server_name[[:space:]]/{/[[:space:]]${MAIN_DOMAIN//./\\.}[[:space:];]/!s/server_name[[:space:]]+/server_name $MAIN_DOMAIN /}" "$OLD"
# Eski blokdagi SSL sertifikat yo'llarini olamiz (snakeoil; haqiqiy HTTPS Cloudflare'da)
CERT=$(grep -m1 -E '^\s*ssl_certificate\s' "$OLD" | awk '{print $2}' | tr -d ';' || true)
KEY=$(grep -m1 -E '^\s*ssl_certificate_key\s' "$OLD" | awk '{print $2}' | tr -d ';' || true)
CERT=${CERT:-/etc/ssl/certs/ssl-cert-snakeoil.pem}
KEY=${KEY:-/etc/ssl/private/ssl-cert-snakeoil.key}
cat > /etc/nginx/conf.d/ojs.conf <<NGX
server {
    listen 80;
    listen 443 ssl;
    server_name $DOMAIN;
    ssl_certificate     $CERT;
    ssl_certificate_key $KEY;

    root $OJS_DIR;
    index index.php;
    client_max_body_size 64M;

    # OJS ichki papkalari tashqaridan ochilmasin (lib/pkp/styles — ikonka shriftlari, ochiq bo'lishi kerak)
    location ^~ /lib/pkp/styles/ { expires 30d; }
    location ~ ^/(cache|classes|dbscripts|lib|locale|registry|tools|vendor)/ { deny all; }
    location ~ /config\.inc\.php$ { deny all; }
    location ~ /\.(?!well-known) { deny all; }

    location / {
        try_files \$uri \$uri/ /index.php\$uri\$is_args\$args;
    }
    location ~ ^(.+\.php)(/.*)?\$ {
        fastcgi_split_path_info ^(.+\.php)(/.*)\$;
        # try_files PATH_INFO'ni bo'shatib yuboradi (nginx muammosi), shuning uchun oldin saqlaymiz
        set \$path_info \$fastcgi_path_info;
        try_files \$fastcgi_script_name =404;
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
        fastcgi_param PATH_INFO \$path_info;
        fastcgi_param HTTPS on;
        fastcgi_pass unix:/run/php/ojs.sock;
        fastcgi_read_timeout 300;
    }
}
NGX
if nginx -t; then
    systemctl reload nginx
    echo "nginx qayta yuklandi"
else
    echo "nginx sozlamasida xato — eski holat tiklanmoqda"
    cp -a "/root/tift-journal.conf.bak.$TS" "$OLD"
    rm -f /etc/nginx/conf.d/ojs.conf
    nginx -t && systemctl reload nginx
    exit 1
fi

echo
echo "TAYYOR. Qolgan ishlar (OJS yuklash, sozlash, import) sudo'siz bajariladi."
echo "Zaxira: /root/tift-journal.conf.bak.$TS"
