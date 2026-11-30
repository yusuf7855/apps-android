# Arka uç (Dart + MongoDB)

Tüm uygulamalar **tek bir** arka ucu paylaşır. Uygulama `x-app-id` başlığı ve `appId` alanıyla ayırt edilir.

## Çalıştırma

```bash
cp .env.example .env            # MONGO_ROOT_PASSWORD, ADMIN_TOKEN doldur (openssl rand -hex 32)
docker compose up -d            # mongo + api (localhost:8080)
docker compose --profile prod up -d   # + Caddy ile otomatik HTTPS (API_DOMAIN gerekli)
```

### Sunucuya tek tıkla kurulum (bilgisayar gerekmez)

1. GitHub → repo → **Settings → Secrets and variables → Actions → New repository secret**:
   `SERVER_HOST` (sunucu IP'si) ve `SERVER_PASSWORD` (root şifresi).
2. **Actions → "Deploy backend to server" → Run workflow**.
   - `report`: sadece durumu ve hata veren servisleri raporlar, hiçbir şeyi değiştirmez.
   - `install`: kurar, hata veren servislere dokunmaz.
   - `all` (varsayılan): kurar ve **zaten hata veren** systemd servislerini / sürekli
     yeniden başlayan Docker konteynerlerini / pm2 süreçlerini durdurur. Hiçbir şeyi silmez.
3. Çalışma günlüğünün sonunda API adresi yazar (alan adı vermezsen `<ip-tireli>.sslip.io`).

`deploy/server-setup.sh` tekrar çalıştırılabilir: `.env` (rastgele şifreler) bir kez
oluşur ve korunur; dolu portları atlayıp boş port seçer; 80/443 nginx'teyse ona
site ekler, boşsa Caddy ile otomatik HTTPS açar; MongoDB'yi her gün `/opt/backups`'a
yedekler (14 gün saklanır). Kurulumdan sonra root şifresini değiştirip SSH anahtarına geçin.

Docker olmadan (yerel MongoDB ile):

```bash
cd backend
export MONGO_URL=mongodb://127.0.0.1:27017/portfolio ADMIN_TOKEN=$(openssl rand -hex 32)
dart run bin/admin.dart seed seed/apps.json
dart run bin/server.dart
```

## Uçlar

| Metot | Yol | Açıklama | Limit |
|---|---|---|---|
| GET | `/health` | Sunucu + veritabanı durumu | — |
| GET | `/v1/apps/:appId/config?platform=&build=` | Uzak ayar + çapraz tanıtım listesi (5 dk önbellek) | 120/dk/IP |
| POST | `/v1/events` | Analitik olay paketi (≤100 olay, ≤256 KB) | 60/dk/IP |
| POST | `/v1/backups` | Şifreli yedek yükleme (≤2 MB) | 10/dk/IP |
| GET | `/v1/backups/:id?appId=` | Şifreli yedeği indirme | 20/dk/IP |
| GET | `/v1/admin/apps` | Tüm uygulamalar | Bearer token |
| PUT | `/v1/admin/apps/:appId` | Uygulama + uzak ayar güncelle | Bearer token |
| GET | `/v1/admin/stats/:appId?days=30` | Günlük aktif kullanıcı, yeni kurulum, en çok olaylar | Bearer token |

Uzak ayarı değiştirmek (ör. geçiş reklamını 6 işlemde bire düşürmek):

```bash
curl -X PUT https://api.alanadin.com/v1/admin/apps/habit \
  -H "authorization: Bearer $ADMIN_TOKEN" -H "content-type: application/json" \
  -d '{"name":{"en":"Streak","tr":"Seri"},"androidPackage":"com.appfactory.habit",
       "config":{"ads":{"interstitialEveryN":6},"habit":{"freeLimit":4}}}'
# Not: PUT tüm belgeyi değiştirir. En kolayı seed/apps.json'u düzenleyip tekrar yüklemek:
#   docker compose run --rm --entrypoint /app/admin api seed seed/apps.json
```

İstatistik: `docker compose run --rm --entrypoint /app/admin api stats habit 14`

## Koleksiyonlar ve saklama süreleri

| Koleksiyon | İçerik | Saklama |
|---|---|---|
| `apps` | Uygulama bilgisi, mağaza kimlikleri, `config` | Kalıcı |
| `events` | Olay adı, özellikler, zaman, platform, sürüm, dil | 180 gün (TTL) |
| `dau` | Uygulama/gün/kurulum (benzersiz) | 400 gün (TTL) |
| `installs` | İlk/son görülme | Son görülmeden 400 gün sonra silinir |
| `backups` | Şifreli yedek (sunucu çözemez) | 365 gün (TTL) |

IP adresi **saklanmaz** (sadece bellekte hız sınırı için kullanılır). Kurulum kimliği rastgele UUID'dir; reklam kimliği, e-posta, isim toplanmaz.

## Güvenlik notları

- MongoDB portu sadece `127.0.0.1`'e açık; internete kapalı. Kimlik doğrulama açık.
- Yönetim uçları sabit-zamanlı karşılaştırmalı Bearer token ister.
- Tüm girdiler doğrulanır (desenler, boyut sınırları, olay/özellik sayısı); hatalı istemci zaman damgaları düzeltilir.
- Yedekler: istemci kodu → `sha256("lookup:app:code")` kimlik + `sha256("key:app:code")` AES-256-GCM anahtarı. 80 bit entropi + okuma hız sınırı → tahmin saldırısı pratikte imkânsız.
- Tek sunucu için bellek içi hız sınırlayıcı yeterli; yatay ölçeklenirken Redis'e taşıyın.
- Yedekleme: `docker compose exec mongo mongodump --archive --gzip -u root -p ... > yedek.gz` (sunucu kurulum betiği bunu günlük cron olarak ekler).
