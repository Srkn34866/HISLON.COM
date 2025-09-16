# Magento 2.4.6-p4 Docker Setup

Bu proje, Docker kullanarak Magento 2.4.6-p4 kurulumu için hazırlanmış eksiksiz bir ortam sağlar.

## Gereksinimler

- Docker ve Docker Compose
- En az 4GB RAM
- MySQL veritabanı (zaten mevcut: host.docker.internal üzerinden erişilebilir)

## Kurulum

### 1. Projeyi Klonlayın/İndirin

Tüm dosyalar zaten oluşturuldu.

### 2. Docker Servislerini Başlatın

```bash
docker-compose up -d
```

### 3. Magento'yu Kurun

Windows için:
```cmd
scripts\install-magento.bat
```

Linux/Mac için:
```bash
chmod +x scripts/install-magento.sh
./scripts/install-magento.sh
```

## Konfigürasyon

### Ortam Değişkenleri (.env)

- **Database**: MySQL (root/root) - host.docker.internal üzerinden
- **Adobe Keys**: Sağladığınız hislon kullanıcı bilgileri
- **Admin**: admin/admin123
- **Base URL**: http://localhost:8080

### Servisler

- **Web Server**: http://localhost:8080
- **Admin Panel**: http://localhost:8080/admin
- **Elasticsearch**: http://localhost:9200
- **RabbitMQ Management**: http://localhost:15672 (magento/magento)
- **Redis**: localhost:6379

## Magento Sürümleri

- **Magento**: 2.4.6-p4
- **PHP**: 8.1.33
- **Elasticsearch**: 7.17.15
- **Redis**: 7-alpine
- **RabbitMQ**: 3.11

## Geliştirme Araçları

Faydalı komutlar için:

Windows:
```cmd
scripts\magento-utils.bat
```

Linux/Mac:
```bash
./scripts/magento-utils.sh
```

### Mevcut Araçlar:
1. Cache Temizleme
2. Reindex İşlemleri
3. Static Content Deploy
4. DI Compilation
5. Database Upgrade
6. Developer/Production Mode
7. Module Yönetimi

## Docker Komutları

### Servisleri Başlat
```bash
docker-compose up -d
```

### Servisleri Durdur
```bash
docker-compose down
```

### Logları Görüntüle
```bash
docker-compose logs -f
```

### PHP Container'a Bağlan
```bash
docker exec -it magento-php bash
```

## Önemli Notlar

1. İlk kurulum 10-15 dakika sürebilir
2. Sample data kurulumu isteğe bağlıdır
3. Developer mode development için önerilir
4. Production mode live ortam için gereklidir

## Dosya İzinleri

Docker otomatik olarak gerekli izinleri ayarlar. Manuel düzenleme gerekirse:

```bash
sudo chown -R www-data:www-data src/
sudo chmod -R 755 src/
sudo chmod -R 777 src/var/ src/pub/ src/generated/
```

## Sorun Giderme

### Cache Problemleri
```bash
docker exec -it magento-php php bin/magento cache:flush
```

### Permission Errors
```bash
docker exec -it magento-php chown -R www-data:www-data /var/www/html
```

### Database Connection
- MySQL'in host.docker.internal üzerinden erişilebilir olduğundan emin olun
- .env dosyasındaki database bilgilerini kontrol edin

### Memory Issues
- Docker'a en az 4GB RAM tahsis edin
- php.ini'de memory_limit = 2G ayarı yapılmıştır

## Güvenlik

Production ortamında:
- Admin URL'sini değiştirin
- Admin şifresini güçlendirin
- HTTPS kullanın
- Firewall kuralları ayarlayın