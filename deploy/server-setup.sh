#!/usr/bin/env bash
# Portfolio backend server setup (Debian/Ubuntu). Idempotent: safe to re-run.
#
#   MODE=report   → only diagnose, change nothing
#   MODE=install  → diagnose + install/start the backend
#   MODE=all      → install + stop services that are already failing (default)
#   API_DOMAIN=api.example.com (optional; default <ip>.sslip.io)
#
# Run by .github/workflows/deploy-backend.yml, or by hand on the server:
#   MODE=all bash /opt/apps-android/deploy/server-setup.sh
#
# Never deletes anything. "Stopping" only touches things that are already
# broken: failed systemd units (disabled so they stop retrying at boot),
# crash-looping Docker containers (restart policy removed, then stopped) and
# errored pm2 processes. Does NOT enable a firewall that is currently off,
# because other apps on this server may rely on open ports.
set -uo pipefail

APP_DIR=/opt/apps-android
MODE=${MODE:-all}
export DEBIAN_FRONTEND=noninteractive

say() { printf '\n\033[1;34m== %s\033[0m\n' "$*"; }
ok() { printf '\033[1;32m✓\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!\033[0m %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

# Is a TCP port in use by something other than our own containers?
port_taken() {
  local owners
  owners=$(ss -H -ltnp "( sport = :$1 )" 2>/dev/null)
  [ -z "$owners" ] && return 1
  # docker-proxy of our own project is fine (re-runs).
  if echo "$owners" | grep -q docker-proxy &&
    docker ps --filter "publish=$1" --format '{{.Names}}' 2>/dev/null | grep -q '^apps-android-'; then
    return 1
  fi
  return 0
}

free_port() {
  local p=$1
  while port_taken "$p"; do p=$((p + 1)); done
  echo "$p"
}

if [ "$(id -u)" -ne 0 ]; then
  echo "Run as root."
  exit 1
fi
if ! have ss; then
  if [ "$MODE" != "report" ] && have apt-get; then
    apt-get install -y -qq iproute2 >/dev/null 2>&1
  else
    warn "'ss' yok (iproute2): port bilgisi eksik olacak"
  fi
fi

# ---------------------------------------------------------------- 1. state
say "1. Sunucu durumu"
. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-unknown OS}"
echo "CPU: $(nproc)  RAM: $(free -h | awk '/^Mem/{print $2" (boş "$7")"}')"
df -h / | awk 'NR==2{print "Disk /: "$2" (dolu "$5")"}'
uptime
echo
echo "Dinlenen portlar:"
ss -H -ltnp 2>/dev/null | awk '{split($4,a,":"); port=a[length(a)]; print "  "port"  "$6}' | sort -n -u

# ------------------------------------------------------- 2. failing things
say "2. Hata veren servisler"
FAILED_UNITS=$(systemctl list-units --state=failed --no-legend --plain 2>/dev/null | awk '{print $1}')
CRASHING=""
if have docker && docker info >/dev/null 2>&1; then
  for id in $(docker ps -aq); do
    name=$(docker inspect -f '{{.Name}}' "$id" | sed 's#^/##')
    status=$(docker inspect -f '{{.State.Status}}' "$id")
    restarts=$(docker inspect -f '{{.RestartCount}}' "$id")
    exitcode=$(docker inspect -f '{{.State.ExitCode}}' "$id")
    policy=$(docker inspect -f '{{.HostConfig.RestartPolicy.Name}}' "$id")
    if [ "$status" = "restarting" ] || [ "$restarts" -ge 5 ] ||
      { [ "$status" = "exited" ] && [ "$exitcode" != "0" ] && [ "$policy" != "no" ] && [ -n "$policy" ]; }; then
      CRASHING="$CRASHING $name"
    fi
  done
fi
PM2_ERRORED=""
if have pm2; then
  PM2_ERRORED=$(pm2 jlist 2>/dev/null | python3 -c '
import json,sys
try:
    for p in json.load(sys.stdin):
        env=p.get("pm2_env",{})
        if env.get("status")=="errored" or env.get("restart_time",0)>=15 and env.get("status")!="online":
            print(p["name"])
except Exception: pass' 2>/dev/null | tr '\n' ' ')
fi

if [ -z "$FAILED_UNITS$CRASHING$PM2_ERRORED" ]; then
  ok "Hata veren servis yok"
fi
for u in $FAILED_UNITS; do
  warn "systemd: $u (failed)"
  journalctl -u "$u" -n 8 --no-pager 2>/dev/null | sed 's/^/      /'
done
for c in $CRASHING; do
  warn "docker: $c ($(docker inspect -f '{{.State.Status}}, {{.RestartCount}} yeniden başlatma' "$c"))"
  docker logs --tail 8 "$c" 2>&1 | sed 's/^/      /'
done
for p in $PM2_ERRORED; do
  warn "pm2: $p (errored)"
done

if [ "$MODE" = "all" ]; then
  for u in $FAILED_UNITS; do
    systemctl stop "$u" 2>/dev/null
    if systemctl is-enabled --quiet "$u" 2>/dev/null; then systemctl disable "$u" 2>/dev/null; fi
    systemctl reset-failed "$u" 2>/dev/null
    ok "durduruldu: $u (açılışta artık denenmeyecek; geri açmak: systemctl enable --now $u)"
  done
  for c in $CRASHING; do
    docker update --restart=no "$c" >/dev/null && docker stop "$c" >/dev/null
    ok "durduruldu: $c (geri başlatmak: docker start $c)"
  done
  for p in $PM2_ERRORED; do
    pm2 stop "$p" >/dev/null && ok "durduruldu: pm2 $p (geri başlatmak: pm2 restart $p)"
  done
  if have pm2 && [ -n "$PM2_ERRORED" ]; then pm2 save >/dev/null 2>&1; fi
fi

if [ "$MODE" = "report" ]; then
  say "Sadece rapor modu: hiçbir şey değiştirilmedi."
  exit 0
fi

# ------------------------------------------------------- 3. base packages
say "3. Temel paketler ve güvenlik"
if ! have apt-get; then
  warn "apt-get yok: bu betik Debian/Ubuntu içindir."
  exit 1
fi
apt-get update -qq
apt-get install -y -qq ca-certificates curl git openssl fail2ban cron >/dev/null
systemctl enable --now fail2ban >/dev/null 2>&1 && ok "fail2ban: SSH kaba kuvvet saldırılarına karşı açık"
if have ufw && ufw status 2>/dev/null | grep -q "Status: active"; then
  ssh_port=$(ss -H -ltnp 2>/dev/null | awk '/sshd/{split($4,a,":"); print a[length(a)]; exit}')
  ufw allow "${ssh_port:-22}/tcp" >/dev/null
  ufw allow 80/tcp >/dev/null
  ufw allow 443/tcp >/dev/null
  ok "ufw kuralları eklendi (SSH ${ssh_port:-22}, 80, 443)"
else
  warn "Güvenlik duvarı (ufw) kapalı; diğer uygulamaları bozmamak için açılmadı."
fi

# ------------------------------------------------------------- 4. docker
say "4. Docker"
if ! have docker; then
  curl -fsSL https://get.docker.com | sh >/dev/null
fi
systemctl enable --now docker >/dev/null 2>&1
if docker compose version >/dev/null 2>&1; then
  ok "$(docker --version), compose $(docker compose version --short)"
else
  apt-get install -y -qq docker-compose-plugin >/dev/null
fi

# ------------------------------------------------------- 5. configuration
say "5. Yapılandırma"
cd "$APP_DIR" || { warn "$APP_DIR yok (dosyalar yüklenmemiş)"; exit 1; }
IP=$(curl -fsS --max-time 5 https://api.ipify.org 2>/dev/null || hostname -I | awk '{print $1}')
DOMAIN=${API_DOMAIN:-}
if [ -z "$DOMAIN" ]; then DOMAIN="$(echo "$IP" | tr . -).sslip.io"; fi
if [ ! -f .env ]; then
  umask 077
  cat >.env <<EOF
MONGO_ROOT_USER=root
MONGO_ROOT_PASSWORD=$(openssl rand -hex 24)
ADMIN_TOKEN=$(openssl rand -hex 32)
API_DOMAIN=$DOMAIN
CORS_ORIGIN=
EOF
  ok ".env oluşturuldu (şifreler rastgele, dosya: $APP_DIR/.env)"
else
  sed -i "s#^API_DOMAIN=.*#API_DOMAIN=$DOMAIN#" .env
  ok ".env mevcut, korunuyor"
fi
chmod 600 .env
# Host ports: keep previous choices, otherwise pick free ones so we never
# clash with other apps on this server (e.g. their own MongoDB on 27017).
grep -q '^API_PORT=' .env || echo "API_PORT=$(free_port 8080)" >>.env
grep -q '^MONGO_PORT=' .env || echo "MONGO_PORT=$(free_port 27017)" >>.env
API_PORT=$(grep '^API_PORT=' .env | cut -d= -f2)
ok "API portu 127.0.0.1:$API_PORT, MongoDB portu 127.0.0.1:$(grep '^MONGO_PORT=' .env | cut -d= -f2)"

# Who owns ports 80/443? Never fight an existing web server.
WEB=$(ss -H -ltnp '( sport = :80 or sport = :443 )' 2>/dev/null | grep -o 'users:(("[^"]*' | cut -d'"' -f2 | sort -u | tr '\n' ' ')
OUR_CADDY=$(docker ps --filter name=apps-android-caddy --format '{{.Names}}' 2>/dev/null)
PROFILE=""
PROXY="none"
if [ -z "$WEB" ] || [ -n "$OUR_CADDY" ]; then
  PROFILE="--profile prod"
  PROXY="caddy"
  ok "80/443 boş: Caddy otomatik HTTPS ile kurulacak ($DOMAIN)"
elif echo "$WEB" | grep -q nginx; then
  PROXY="nginx"
  ok "Mevcut nginx bulundu: API onun arkasına eklenecek"
else
  warn "80/443 başka bir program kullanıyor ($WEB). API sadece sunucu içinden erişilebilir olacak;"
  warn "o programın ayarına $DOMAIN → http://127.0.0.1:<API_PORT> yönlendirmesi eklenmeli."
fi

# ---------------------------------------------------------------- 6. start
say "6. Arka ucu başlat (MongoDB + API)"
# shellcheck disable=SC2086
docker compose -p apps-android $PROFILE up -d --build 2>&1 | tail -n 5
healthy=0
for _ in $(seq 1 60); do
  if curl -fsS --max-time 3 http://127.0.0.1:$API_PORT/health >/dev/null 2>&1; then
    healthy=1
    break
  fi
  sleep 3
done
if [ "$healthy" = 1 ]; then
  ok "API sağlıklı: http://127.0.0.1:$API_PORT/health"
  docker compose -p apps-android run --rm --entrypoint /app/admin api seed seed/apps.json 2>&1 | tail -n 3
else
  warn "API 3 dakikada ayağa kalkmadı. Son loglar:"
  docker compose -p apps-android logs --tail 30 api mongo 2>&1 | sed 's/^/      /'
fi

if [ "$PROXY" = "nginx" ]; then
  conf=/etc/nginx/sites-available/portfolio-api.conf
  cat >"$conf" <<EOF
server {
    listen 80;
    server_name $DOMAIN;
    client_max_body_size 3m;
    location / {
        proxy_pass http://127.0.0.1:$API_PORT;
        proxy_set_header Host \$host;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF
  if [ -d /etc/nginx/sites-enabled ]; then ln -sf "$conf" /etc/nginx/sites-enabled/portfolio-api.conf; fi
  if nginx -t >/dev/null 2>&1; then
    systemctl reload nginx && ok "nginx: $DOMAIN → API"
    if have certbot; then
      certbot --nginx -d "$DOMAIN" --non-interactive --agree-tos \
        --register-unsafely-without-email --redirect >/dev/null 2>&1 &&
        ok "HTTPS sertifikası alındı (certbot)" ||
        warn "certbot sertifika alamadı; alan adının bu sunucuyu gösterdiğini kontrol et"
    else
      warn "certbot yok: HTTPS için 'apt install certbot python3-certbot-nginx' sonra betiği tekrar çalıştır"
    fi
  else
    rm -f /etc/nginx/sites-enabled/portfolio-api.conf
    warn "nginx yapılandırma testi başarısız; mevcut nginx ayarına dokunulmadı"
  fi
fi

# --------------------------------------------------------------- 7. backup
say "7. Günlük MongoDB yedeği"
mkdir -p /opt/backups
cat >/etc/cron.daily/apps-android-mongo-backup <<'EOF'
#!/bin/sh
# Daily MongoDB dump, kept for 14 days.
cd /opt/apps-android || exit 0
. ./.env
docker compose -p apps-android exec -T mongo mongodump --archive --gzip \
  -u "$MONGO_ROOT_USER" -p "$MONGO_ROOT_PASSWORD" --authenticationDatabase admin \
  > "/opt/backups/mongo-$(date +%F).gz" 2>/dev/null
find /opt/backups -name 'mongo-*.gz' -mtime +14 -delete
EOF
chmod 700 /etc/cron.daily/apps-android-mongo-backup
ok "Her gece yedek: /opt/backups (14 gün saklanır)"

# -------------------------------------------------------------- summary
say "Özet"
docker compose -p apps-android ps --format 'table {{.Name}}\t{{.Status}}' 2>/dev/null
case "$PROXY" in
  caddy | nginx) echo "API adresi: https://$DOMAIN  (sertifika birkaç dakika sürebilir)" ;;
  *) echo "API (sadece sunucu içi): http://127.0.0.1:$API_PORT" ;;
esac
echo "Uygulama derlemesi için: --dart-define=API_BASE_URL=https://$DOMAIN"
echo "Yönetim anahtarı (ADMIN_TOKEN) sunucuda: $APP_DIR/.env"
