#!/usr/bin/env bash
# Portfolio backend server setup (Debian/Ubuntu). Idempotent: safe to re-run.
#
#   MODE=report   → only diagnose, change nothing
#   MODE=install  → diagnose + install/start the backend
#   MODE=all      → install + stop services that are already failing (default)
#   MODE=cleanup-report → list what could be deleted, delete nothing
#   MODE=cleanup  → delete only regenerable leftovers (caches, unused pulled
#                   images, old logs, unreferenced expired certificates)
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
# Ubuntu's needrestart would restart services (docker, nginx, …) after apt
# runs; on a shared production server that means downtime. Never do that.
export NEEDRESTART_SUSPEND=1 NEEDRESTART_MODE=l

# Install only what is missing: `apt-get install` on an installed package
# would upgrade it (and its libraries) as a side effect.
apt_missing() {
  local want=() p
  for p in "$@"; do
    dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q "install ok installed" || want+=("$p")
  done
  [ "${#want[@]}" -eq 0 ] && return 0
  [ -n "${APT_UPDATED:-}" ] || { apt-get update -qq; APT_UPDATED=1; }
  apt-get install -y -qq --no-install-recommends "${want[@]}" >/dev/null
}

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
  if grep -q docker-proxy <<<"$owners" &&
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
    apt_missing iproute2 2>/dev/null
  else
    warn "'ss' yok (iproute2): port bilgisi eksik olacak"
  fi
fi

# ---------------------------------------------------------------- cleanup
# MODE=cleanup-report lists what could go; MODE=cleanup deletes only part A
# (things that are regenerated automatically). Part B can hold data and is
# never deleted by this script.
if [ "$MODE" = cleanup-report ] || [ "$MODE" = cleanup ]; then
  DO=0
  [ "$MODE" = cleanup ] && DO=1
  disk() { df -h / | awk 'NR==2{print "Disk /: "$2" (dolu "$5", boş "$4")"}'; }
  say "Temizlik ($MODE)"
  disk
  DOCKER=0
  if have docker && docker info >/dev/null 2>&1; then DOCKER=1; fi

  say "A. Güvenle silinebilenler (gerektiğinde kendiliğinden yeniden oluşur)"
  if [ "$DOCKER" = 1 ]; then
    echo "Docker kullanımı:"
    docker system df 2>/dev/null | sed 's/^/  /'
    # One-off jobs (migrations…) that finished successfully over a week ago;
    # `docker compose up` recreates them when needed.
    now=$(date +%s)
    for id in $(docker ps -aq --filter status=exited); do
      code=$(docker inspect -f '{{.State.ExitCode}}' "$id")
      fin=$(date -d "$(docker inspect -f '{{.State.FinishedAt}}' "$id")" +%s 2>/dev/null || echo "$now")
      days=$(((now - fin) / 86400))
      name=$(docker inspect -f '{{.Name}}' "$id" | sed 's#^/##')
      if [ "$code" = 0 ] && [ "$days" -ge 7 ]; then
        echo "  bitmiş tek seferlik konteyner: $name ($days gün önce bitti)"
        [ "$DO" = 1 ] && docker rm "$id" >/dev/null && ok "silindi: konteyner $name"
      elif [ "$code" != 0 ]; then
        warn "hata ile kapanmış konteyner (silinmedi): $name (kod $code, $days gün önce)"
      fi
    done
    used=$(docker ps -aq | xargs -r docker inspect -f '{{.Image}}' | sort -u)
    # Images a compose project built here are kept (rebuilding them on this
    # small server is slow); pulled images can always be pulled again.
    echo "Hiçbir konteynerin kullanmadığı imajlar:"
    docker images --no-trunc --format '{{.ID}}\t{{.Repository}}:{{.Tag}}\t{{.Size}}' |
      while IFS=$'\t' read -r iid ref size; do
        grep -qx "$iid" <<<"$used" && continue
        created=$(date -d "$(docker image inspect -f '{{.Created}}' "$iid")" +%s 2>/dev/null || echo "$now")
        days=$(((now - created) / 86400))
        proj=$(docker image inspect -f '{{index .Config.Labels "com.docker.compose.project"}}' "$iid" 2>/dev/null)
        if [ -n "$proj" ] && [ "$proj" != "<no value>" ]; then
          echo "  $ref  ($days gün, $size) — $proj projesinin kendi imajı, korunacak"
        elif [ "$days" -lt 7 ]; then
          echo "  $ref  ($days gün, $size) — 7 günden yeni, korunacak"
        else
          echo "  $ref  ($days gün, $size) — silinecek"
        fi
      done
    if [ "$DO" = 1 ]; then
      docker image prune -a -f --filter until=168h --filter 'label!=com.docker.compose.project' 2>/dev/null |
        tail -n 1 | sed 's/^/  /'
      docker builder prune -a -f 2>/dev/null | tail -n 1 | sed 's/^/  /'
      docker network prune -f >/dev/null 2>&1
      ok "Docker: kullanılmayan imajlar, derleme önbelleği ve ağlar temizlendi"
    fi
  fi

  echo "Paket önbelleği: $(du -sh /var/cache/apt/archives 2>/dev/null | cut -f1)"
  AUTO=$(apt-get -s autoremove 2>/dev/null | awk '/^Remv/{print $2}' | tr '\n' ' ')
  echo "Artık gerekmeyen paketler (eski çekirdekler dahil): ${AUTO:-yok}"
  if [ "$DO" = 1 ]; then
    apt-get clean
    [ -n "$AUTO" ] && apt-get -y -qq autoremove --purge >/dev/null 2>&1 && ok "apt: $AUTO kaldırıldı"
    ok "apt önbelleği temizlendi"
  fi

  echo "Sistem günlüğü (journal): $(journalctl --disk-usage 2>/dev/null | grep -oE '[0-9.]+[KMGT]' | head -n 1)"
  OLDLOGS=$(find /var/log -type f \( -name '*.gz' -o -name '*.[0-9]' -o -name '*.old' \) -mtime +30 2>/dev/null)
  echo "30 günden eski, döndürülmüş günlük dosyaları: $(echo "$OLDLOGS" | grep -c . ) dosya, $(echo "$OLDLOGS" | xargs -r du -ch 2>/dev/null | tail -n 1 | cut -f1)"
  if [ "$DO" = 1 ]; then
    journalctl --vacuum-time=30d --vacuum-size=500M >/dev/null 2>&1
    echo "$OLDLOGS" | xargs -r rm -f
    ok "30 günden eski günlükler silindi (journal en fazla 500 MB)"
  fi

  CACHES=$(ls -d /root/.npm/_cacache /home/*/.npm/_cacache /root/.cache/yarn /home/*/.cache/yarn \
    /usr/local/share/.cache/yarn /root/.cache/pip /home/*/.cache/pip 2>/dev/null)
  for c in $CACHES; do
    echo "  indirme önbelleği: $c ($(du -sh "$c" 2>/dev/null | cut -f1))"
    [ "$DO" = 1 ] && rm -rf "$c" && ok "silindi: $c"
  done

  if have snap; then
    snap list --all 2>/dev/null | awk '/disabled/{print $1, $3}' | while read -r sn rev; do
      echo "  eski snap sürümü: $sn (rev $rev)"
      [ "$DO" = 1 ] && snap remove "$sn" --revision="$rev" >/dev/null 2>&1 && ok "silindi: snap $sn rev $rev"
    done
  fi

  # Expired certificates that no config file refers to (certbot keeps
  # failing to renew them). Referenced ones mean a broken HTTPS/mail setup.
  if have certbot; then
    certbot certificates 2>/dev/null | awk '/Certificate Name:/{n=$3} /INVALID: EXPIRED/{print n}' | while read -r cn; do
      refs=$(grep -RIl "/etc/letsencrypt/live/$cn/" /etc 2>/dev/null | grep -v '^/etc/letsencrypt/')
      if [ -z "$refs" ]; then
        echo "  süresi dolmuş, hiçbir yerde kullanılmayan sertifika: $cn"
        [ "$DO" = 1 ] && certbot delete --cert-name "$cn" --non-interactive >/dev/null 2>&1 && ok "silindi: sertifika $cn"
      else
        warn "süresi dolmuş ama KULLANILAN sertifika (silinmedi): $cn → $(echo "$refs" | tr '\n' ' ')"
      fi
    done
  fi

  for f in "$APP_DIR/api-image.tar.gz" /tmp/apps-android-certbot.log; do
    if [ -f "$f" ]; then
      echo "  kurulumdan kalan dosya: $f"
      [ "$DO" = 1 ] && rm -f "$f"
    fi
  done

  say "B. Karar gerektirenler (veri içerebilir, SİLİNMEDİ)"
  # Everything that points at a directory: running processes, nginx,
  # systemd units, docker mounts / compose folders, cron, pm2 dump files.
  REFS=$(
    for p in /proc/[0-9]*; do
      readlink "$p/cwd" 2>/dev/null
      tr '\0' ' ' <"$p/cmdline" 2>/dev/null
      echo
    done
    nginx -T 2>/dev/null
    cat /etc/systemd/system/*.service /etc/systemd/system/*/*.service 2>/dev/null
    cat /var/spool/cron/crontabs/* /etc/crontab /etc/cron.d/* 2>/dev/null
    cat /root/.pm2/dump.pm2 /home/*/.pm2/dump.pm2 2>/dev/null
    if [ "$DOCKER" = 1 ]; then
      docker ps -aq | xargs -r docker inspect -f \
        '{{range .Mounts}}{{.Source}} {{end}}{{index .Config.Labels "com.docker.compose.project.working_dir"}}'
    fi
  )
  echo "Hiçbir yerde kullanılmayan klasörler (site, proje):"
  found=0
  for d in /var/www/*/ /root/*/ /home/*/*/ /opt/*/; do
    [ -d "$d" ] || continue
    d=${d%/}
    case "$d" in /opt/containerd | /opt/apps-android | /opt/backups | /var/www/html) continue ;; esac
    # here-string, not a pipe: with pipefail, grep -q exiting early would
    # SIGPIPE the writer and make the test fail on large input.
    grep -qF "$d" <<<"$REFS" && continue
    found=1
    echo "  $d  ($(du -sh "$d" 2>/dev/null | cut -f1), son değişiklik $(date -r "$d" +%F))"
  done
  [ "$found" = 1 ] || echo "  yok"

  if [ "$DOCKER" = 1 ]; then
    echo "Hiçbir konteynere bağlı olmayan Docker volume'ları (veritabanı verisi olabilir):"
    vols=$(docker volume ls -qf dangling=true)
    [ -n "$vols" ] || echo "  yok"
    for v in $vols; do
      mp=$(docker volume inspect -f '{{.Mountpoint}}' "$v")
      echo "  $v  ($(du -sh "$mp" 2>/dev/null | cut -f1), oluşturma $(docker volume inspect -f '{{.CreatedAt}}' "$v" | cut -c1-10))"
    done
  fi

  echo "14 günden eski büyük yedek/arşiv dosyaları (>50 MB):"
  big=$(find /root /home /var/www /opt /var/backups -xdev -type f -size +50M -mtime +14 \
    \( -name '*.sql*' -o -name '*.dump' -o -name '*.tar*' -o -name '*.zip' -o -name '*.gz' \
    -o -name '*.bak' -o -name '*.rar' -o -name '*.7z' \) 2>/dev/null | grep -v '^/opt/backups/mongo-')
  if [ -n "$big" ]; then
    echo "$big" | while read -r f; do echo "  $f  ($(du -h "$f" | cut -f1), $(date -r "$f" +%F))"; done
  else
    echo "  yok"
  fi

  echo "Etkin olmayan nginx site dosyaları:"
  for f in /etc/nginx/sites-available/*; do
    [ -f "$f" ] || continue
    [ -e "/etc/nginx/sites-enabled/$(basename "$f")" ] || echo "  $f"
  done

  echo "Durdurulmuş özel servisler:"
  for f in /etc/systemd/system/*.service; do
    [ -f "$f" ] || continue
    u=$(basename "$f")
    if ! systemctl is-active --quiet "$u" 2>/dev/null && ! systemctl is-enabled --quiet "$u" 2>/dev/null; then
      echo "  $u"
    fi
  done

  echo "Büyük klasörler:"
  du -xsh /var/www /root /home /opt /var/lib/docker /var/lib/containerd /var/lib/mongodb /var/log /var/mail /var/vmail /var/lib/redis 2>/dev/null |
    sort -rh | sed 's/^/  /'

  say "Sonuç"
  disk
  [ "$DO" = 1 ] || echo "Sadece liste: hiçbir şey silinmedi."
  exit 0
fi

# ---------------------------------------------------------------- 1. state
say "1. Sunucu durumu"
. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-unknown OS} ($(uname -m))"
echo "CPU: $(nproc)  RAM: $(free -h | awk '/^Mem/{print $2" (kullanılabilir "$7")"}')  Swap: $(free -h | awk '/^Swap/{print $2}')"
df -h / | awk 'NR==2{print "Disk /: "$2" (dolu "$5", boş "$4")"}'
uptime
echo "Son açılışlar:"
journalctl --list-boots --no-pager 2>/dev/null | tail -n 3 | sed 's/^/  /'
echo
echo "Dinlenen portlar (port  adres  program):"
LISTEN=$(ss -H -ltnp 2>/dev/null | awk '{
  proc = $6; for (i = 7; i <= NF; i++) proc = proc " " $i
  name = proc; if (match(proc, /\(\("[^"]+"/)) name = substr(proc, RSTART + 3, RLENGTH - 4)
  n = split($4, a, ":"); port = a[n]; addr = substr($4, 1, length($4) - length(port) - 1)
  print port "\t" addr "\t" name }' | sort -n -u)
echo "$LISTEN" | awk -F'\t' '{printf "  %-6s %-24s %s\n", $1, $2, $3}'

# Databases / caches reachable from the internet are the classic way servers
# get wiped or ransomed.
FW="kapalı"
if have ufw && ufw status 2>/dev/null | grep -q "Status: active"; then
  FW="ufw açık"
elif iptables -S INPUT 2>/dev/null | head -n 1 | grep -qE -- '-P INPUT (DROP|REJECT)'; then
  FW="iptables (varsayılan: engelle)"
fi
echo "Güvenlik duvarı: $FW"
if [ "$FW" = "ufw açık" ]; then
  echo "ufw izinleri: $(ufw status 2>/dev/null | awk '/ALLOW/ && $1 !~ /\(v6\)/ {print $1}' | sort -u | tr '\n' ' ')"
fi
echo "$LISTEN" | awk -F'\t' '
  $3 ~ /^(mongod|redis-server|mysqld|mariadbd|postgres|memcached|elasticsearch|clickhouse)/ &&
  $2 !~ /^(127\.|\[::1\]|localhost)/ {print $3 "\t" $2 ":" $1}' | while IFS=$'\t' read -r name where; do
  warn "$name tüm ağlara açık dinliyor ($where). Güvenlik duvarı: $FW — internetten erişilebiliyorsa risklidir."
done

# ------------------------------------------------------- 2. failing things
say "2. Hata veren servisler"
FAILED_UNITS=$(systemctl list-units --state=failed --no-legend --plain 2>/dev/null | awk '{print $1}')
# Units stuck in a crash/restart loop that systemd has not marked failed yet.
LOOPING_UNITS=$(systemctl list-units --type=service --all --no-legend --plain 2>/dev/null |
  awk '$4 == "auto-restart" {print $1}')
for u in $(systemctl list-units --type=service --state=running --no-legend --plain 2>/dev/null | awk '{print $1}'); do
  n=$(systemctl show -p NRestarts --value "$u" 2>/dev/null)
  if [ "${n:-0}" -ge 5 ] 2>/dev/null; then
    warn "systemd: $u çalışıyor ama bu açılıştan beri $n kez çöküp yeniden başladı"
  fi
done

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
    elif [ "$status" = "exited" ] && [ "$exitcode" != "0" ]; then
      warn "docker: $name daha önce hata ile kapanmış (kod $exitcode), zaten durmuş; dokunulmadı"
    fi
  done
  echo "Docker konteynerleri:"
  docker ps -a --format '  {{.Names}}\t{{.Status}}' 2>/dev/null
fi

# pm2: find every running pm2 daemon (any user, nvm or global install).
PM2_BAD=""   # lines: user|PM2_HOME|node|pm2-bin|pm_id|name
PM2_FOUND=0
pm2_run() { # user home node bin args...
  local user=$1 home=$2 node=$3 bin=$4
  shift 4
  if [ "$user" = root ]; then
    PM2_HOME=$home "$node" "$bin" "$@"
  else
    runuser -u "$user" -- env PM2_HOME="$home" "$node" "$bin" "$@"
  fi
}
while read -r pid user; do
  [ -n "$pid" ] || continue
  PM2_FOUND=1
  home=$(ps -o args= -p "$pid" | sed -n 's/.*God Daemon (\(.*\)).*/\1/p')
  penv=$(tr '\0' '\n' <"/proc/$pid/environ" 2>/dev/null)
  [ -n "$home" ] || home=$(echo "$penv" | sed -n 's/^PM2_HOME=//p')
  node=$(readlink -f "/proc/$pid/exe")
  launched=$(echo "$penv" | sed -n 's/^_=//p' | grep '/pm2$')
  nodedir=$(dirname "$node")
  bin=""
  for c in "$launched" "$nodedir/pm2" "$nodedir/../lib/node_modules/pm2/bin/pm2" \
    "$(command -v pm2 2>/dev/null)" /usr/lib/node_modules/pm2/bin/pm2 \
    /usr/local/lib/node_modules/pm2/bin/pm2; do
    if [ -n "$c" ] && [ -e "$c" ]; then bin=$(readlink -f "$c"); break; fi
  done
  if [ -z "$bin" ] || [ -z "$home" ]; then
    warn "pm2 ($user) çalışıyor ama komutu bulunamadı; kontrol edilemedi"
    continue
  fi
  echo "pm2 uygulamaları ($user):"
  rows=$(pm2_run "$user" "$home" "$node" "$bin" jlist </dev/null 2>/dev/null | python3 -c '
import json, sys, time
raw = sys.stdin.read()
apps = None
for i in [i for i, ch in enumerate(raw) if ch == "["]:
    try:
        apps = json.loads(raw[i:raw.rindex("]") + 1])
        break
    except Exception:
        pass
if not isinstance(apps, list):
    sys.exit(0)
now = time.time() * 1000
for p in apps:
    env = p.get("pm2_env", {})
    st = env.get("status", "?")
    rs = env.get("restart_time", 0)
    up = (now - env.get("pm_uptime", now)) / 1000
    mem = (p.get("monit") or {}).get("memory", 0) // 1048576
    bad = st in ("errored", "waiting restart") or (rs >= 10 and up < 120 and st != "stopped")
    print("%s|%s|%s|%d|%d|%d|%s|%s" % (p.get("pm_id"), p.get("name"), st, rs, up, mem,
                                       "BAD" if bad else "", env.get("pm_err_log_path", "")))
')
  while IFS='|' read -r id name st rs up mem bad errlog; do
    [ -n "$id" ] || continue
    printf '  %-4s %-28s %-16s yeniden başlama: %-5s açık: %ss  bellek: %sMB\n' "$id" "$name" "$st" "$rs" "$up" "$mem"
    if [ "$bad" = BAD ]; then
      warn "pm2: $name ($user) hata veriyor: durum $st, $rs yeniden başlama"
      PM2_BAD="$PM2_BAD$user|$home|$node|$bin|$id|$name
"
      if [ -f "$errlog" ]; then tail -n 8 "$errlog" | cut -c1-300 | sed 's/^/      /'; fi
    fi
  done <<<"$rows"
done < <(ps -eo pid=,user=,args= | awk '/PM2 v[0-9.]+: God Daemon/ {print $1, $2}')
[ "$PM2_FOUND" = 1 ] || echo "pm2 çalışmıyor."

if [ -z "$FAILED_UNITS$LOOPING_UNITS$CRASHING$PM2_BAD" ]; then
  ok "Durmuş/çöken servis yok (systemd, docker, pm2)"
fi
for u in $FAILED_UNITS; do
  warn "systemd: $u (failed)"
  journalctl -u "$u" -n 8 --no-pager 2>/dev/null | sed 's/^/      /'
done
for u in $LOOPING_UNITS; do
  warn "systemd: $u sürekli çöküp yeniden başlıyor"
  journalctl -u "$u" -n 8 --no-pager 2>/dev/null | sed 's/^/      /'
done
for c in $CRASHING; do
  warn "docker: $c ($(docker inspect -f '{{.State.Status}}, {{.RestartCount}} yeniden başlatma' "$c"))"
  docker logs --tail 8 "$c" 2>&1 | sed 's/^/      /'
done

# Sites whose backend is down show up as upstream errors in nginx's log.
if have nginx; then
  if nginx -t >/dev/null 2>&1; then
    ok "nginx yapılandırması geçerli"
  else
    warn "nginx yapılandırma testi hata veriyor:"
    nginx -t 2>&1 | tail -n 4 | sed 's/^/      /'
  fi
  today=$(date +%Y/%m/%d)
  # count, last time seen, upstream, error — boot-time noise is easy to spot.
  UP=$(for f in /var/log/nginx/*error*.log; do [ -f "$f" ] && tail -n 20000 "$f"; done 2>/dev/null |
    grep "^$today" |
    sed -nE 's/^[0-9/]+ ([0-9:]+) \[(error|crit|alert|emerg)\] [0-9]+#[0-9]+: (\*[0-9]+ )?([^,]*).*upstream: "([^"]+)".*/\1\t\5  \4/p' |
    sed -E 's#(https?://[^/ ]+)/[^ ]*#\1#; s/ while [a-z].*$//' |
    awk -F'\t' '{c[$2]++; if (!($2 in first)) first[$2] = $1; last[$2] = $1}
      END {for (k in c) printf "%5d  %s–%s  %s\n", c[k], first[k], last[k], k}' |
    sort -rn | head -n 10)
  if [ -n "$UP" ]; then
    warn "nginx bugün arka uca ulaşamadı (sayı, ilk–son saat; sunucu açılışı $(uptime -s | cut -c12-16)):"
    echo "$UP" | sed 's/^/      /'
    for port in $(echo "$UP" | grep -oE 'https?://[^ ]+' | sed -nE 's/.*:([0-9]+)$/\1/p' | sort -u); do
      echo "$LISTEN" | awk -F'\t' -v p="$port" '$1 == p {f = 1} END {exit !f}' ||
        warn "port $port'ta çalışan program yok: nginx'in yönlendirdiği uygulama kapalı"
    done
  else
    ok "nginx bugün arka uç hatası kaydetmedi"
  fi
fi

# Out-of-memory kills (this boot and the previous one).
for b in 0 -1; do
  oom=$(journalctl -k -b "$b" --no-pager 2>/dev/null | grep -oE 'Killed process [0-9]+ \([^)]+\)' |
    sed -E 's/.*\((.*)\)/\1/' | sort | uniq -c | sort -rn | head -n 5 | tr -s ' ' | tr '\n' ',')
  [ "$b" = 0 ] && label="bu açılışta" || label="önceki açılışta"
  if [ -n "$oom" ]; then warn "Bellek yetmediği için kapatılan süreçler ($label): ${oom%,}"; fi
done

echo "Bu açılıştaki hata kayıtları (program başına):"
journalctl -p err -b --no-pager -o short-unix 2>/dev/null | grep -v "^--" | awk '{print $3}' |
  sed -E 's/\[[0-9]+\]//; s/:$//' | sort | uniq -c | sort -rn | head -n 8 | sed 's/^/  /'
echo "En çok bellek kullananlar:"
ps -eo pid,user,%cpu,%mem,etime,comm --sort=-%mem | head -n 8 | sed 's/^/  /'

if [ "$MODE" = "all" ]; then
  for u in $FAILED_UNITS $LOOPING_UNITS; do
    systemctl stop "$u" 2>/dev/null
    if systemctl is-enabled --quiet "$u" 2>/dev/null; then systemctl disable "$u" 2>/dev/null; fi
    systemctl reset-failed "$u" 2>/dev/null
    ok "durduruldu: $u (açılışta artık denenmeyecek; geri açmak: systemctl enable --now $u)"
  done
  for c in $CRASHING; do
    docker update --restart=no "$c" >/dev/null && docker stop "$c" >/dev/null
    ok "durduruldu: $c (geri başlatmak: docker start $c)"
  done
  saved=""
  while IFS='|' read -r user home node bin id name; do
    [ -n "$id" ] || continue
    pm2_run "$user" "$home" "$node" "$bin" stop "$id" </dev/null >/dev/null 2>&1 &&
      ok "durduruldu: pm2 $name (geri başlatmak: pm2 restart $name)"
    case " $saved " in *" $user "*) ;; *)
      pm2_run "$user" "$home" "$node" "$bin" save </dev/null >/dev/null 2>&1
      saved="$saved $user"
      ;;
    esac
  done <<<"$PM2_BAD"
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
# python3-systemd: Ubuntu's sshd jail reads the journal.
apt_missing ca-certificates curl openssl fail2ban python3-systemd cron
systemctl enable --now fail2ban >/dev/null 2>&1
sleep 2
if systemctl is-active --quiet fail2ban; then
  ok "fail2ban: SSH kaba kuvvet saldırılarına karşı açık"
else
  warn "fail2ban başlamadı; kapatıldı (diğer servisleri etkilemez)"
  systemctl disable --now fail2ban >/dev/null 2>&1
  systemctl reset-failed fail2ban >/dev/null 2>&1
fi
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
  apt_missing docker-compose-plugin
fi

# ------------------------------------------------------- 5. configuration
say "5. Yapılandırma"
cd "$APP_DIR" || { warn "$APP_DIR yok (dosyalar yüklenmemiş)"; exit 1; }
IP=$(curl -fsS --max-time 5 https://api.ipify.org 2>/dev/null || hostname -I | awk '{print $1}')
DOMAIN=${API_DOMAIN:-}
if [ -z "$DOMAIN" ]; then DOMAIN="$(echo "$IP" | tr . -).sslip.io"; fi
# Never take over a name another site on this server already serves.
other_sites_with() {
  grep -RlE "server_name[^;]*[[:space:]]${1//./\\.}([[:space:]]|;)" \
    /etc/nginx/sites-enabled/ /etc/nginx/conf.d/ 2>/dev/null | grep -v 'portfolio-api.conf$'
}
if have nginx && [ -n "$(other_sites_with "$DOMAIN")" ]; then
  if [ -z "${API_DOMAIN:-}" ]; then
    warn "$DOMAIN başka bir sitede kullanılıyor ($(other_sites_with "$DOMAIN" | xargs -n1 basename | tr '\n' ' ')); API için api.$DOMAIN seçildi"
    for f in $(other_sites_with "$DOMAIN"); do
      echo "    $f:"
      grep -nE 'listen|server_name|return|proxy_pass|root |ssl_certificate ' "$f" | sed 's/^/      /'
    done
    DOMAIN="api.$DOMAIN"
  else
    warn "$DOMAIN başka bir sitede kullanılıyor ($(other_sites_with "$DOMAIN" | xargs -n1 basename | tr '\n' ' ')); nginx'e eklenmeyecek, başka bir alan adı ver"
    NGINX_CONFLICT=1
  fi
fi
# The workflow passes API_DOMAIN='' when no domain is given; an (empty)
# environment variable would override .env during compose interpolation.
export API_DOMAIN="$DOMAIN"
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
elif grep -q nginx <<<"$WEB"; then
  PROXY="nginx"
  ok "Mevcut nginx bulundu: API onun arkasına eklenecek"
else
  warn "80/443 başka bir program kullanıyor ($WEB). API sadece sunucu içinden erişilebilir olacak;"
  warn "o programın ayarına $DOMAIN → http://127.0.0.1:<API_PORT> yönlendirmesi eklenmeli."
fi

# ---------------------------------------------------------------- 6. start
say "6. Arka ucu başlat (MongoDB + API)"
BUILD="--build"
if [ -f "$APP_DIR/api-image.tar.gz" ] && [ "$(uname -m)" = x86_64 ]; then
  # Prebuilt by the deploy workflow: no compiler run on this server.
  if docker load -i "$APP_DIR/api-image.tar.gz" >/dev/null; then
    rm -f "$APP_DIR/api-image.tar.gz"
    BUILD="--no-build"
    ok "API imajı yüklendi (GitHub'da derlendi)"
  fi
fi
# shellcheck disable=SC2086
docker compose -p apps-android $PROFILE up -d $BUILD 2>&1 | tail -n 5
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

if [ "$PROXY" = "nginx" ] && [ -z "${NGINX_CONFLICT:-}" ]; then
  conf=/etc/nginx/sites-available/portfolio-api.conf
  # certbot adds its HTTPS block to this file, so keep it on re-runs unless
  # the domain or the API port changed.
  if [ ! -f "$conf" ] || ! grep -q "server_name $DOMAIN;" "$conf" ||
    ! grep -q "proxy_pass http://127.0.0.1:$API_PORT;" "$conf"; then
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
  fi
  if [ -d /etc/nginx/sites-enabled ]; then ln -sf "$conf" /etc/nginx/sites-enabled/portfolio-api.conf; fi
  if nginx -t >/dev/null 2>&1; then
    systemctl reload nginx && ok "nginx: $DOMAIN → API"
    if ! have certbot && [ -x /snap/bin/certbot ]; then PATH="$PATH:/snap/bin"; fi
    if ! have certbot; then
      apt_missing certbot python3-certbot-nginx 2>/dev/null
    fi
    if have certbot; then
      # --reinstall: reuse a valid certificate and (re)write its HTTPS block.
      certbot --nginx -d "$DOMAIN" --non-interactive --agree-tos --reinstall \
        --register-unsafely-without-email --redirect >/tmp/apps-android-certbot.log 2>&1 ||
        warn "certbot sertifika alamadı; alan adının bu sunucuyu gösterdiğini kontrol et"
    else
      warn "certbot yok: HTTPS için 'apt install certbot python3-certbot-nginx' sonra betiği tekrar çalıştır"
    fi
    # End-to-end check through nginx, exactly as the apps will call it.
    sleep 1
    if curl -fsS --max-time 10 --resolve "$DOMAIN:443:127.0.0.1" "https://$DOMAIN/health" >/dev/null 2>&1; then
      ok "HTTPS çalışıyor: https://$DOMAIN/health"
    else
      warn "https://$DOMAIN/health yanıt vermedi (nginx/certbot ayarını kontrol et)"
      echo "    certbot çıktısı:"
      tail -n 25 /tmp/apps-android-certbot.log 2>/dev/null | sed 's/^/      /'
      echo "    $conf:"
      grep -nE 'listen|server_name|ssl_certificate|return|include' "$conf" | sed 's/^/      /'
      echo "    $DOMAIN adını kullanan diğer siteler: $(other_sites_with "$DOMAIN" | tr '\n' ' ')"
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
docker ps -a --filter label=com.docker.compose.project=apps-android --format 'table {{.Names}}\t{{.Status}}' 2>/dev/null
case "$PROXY" in
  caddy | nginx) echo "API adresi: https://$DOMAIN  (sertifika birkaç dakika sürebilir)" ;;
  *) echo "API (sadece sunucu içi): http://127.0.0.1:$API_PORT" ;;
esac
echo "Uygulama derlemesi için: --dart-define=API_BASE_URL=https://$DOMAIN"
echo "Yönetim anahtarı (ADMIN_TOKEN) sunucuda: $APP_DIR/.env"
