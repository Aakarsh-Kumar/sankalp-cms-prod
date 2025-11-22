# GCP Deployment Files Overview

This directory contains all the necessary files for deploying the Sankalp CMS application on Google Cloud Platform (GCP) using Docker.

## 📁 Production Files Created

### Core Deployment Files
1. **`Dockerfile.production`** - Optimized Docker image for production PHP application
2. **`docker-compose.production.yml`** - Production Docker Compose configuration
3. **`.env.production`** - Production environment template
4. **`deploy-gcp.sh`** - Automated deployment script

### Configuration Files
5. **`docker-compose/nginx/production.conf`** - Production Nginx configuration
6. **`docker-compose/php/production.ini`** - Production PHP settings

### Documentation
7. **`DEPLOYMENT_GUIDE.md`** - Complete step-by-step deployment guide
8. **`QUICK_START.md`** - Quick 5-minute deployment guide
9. **`DEPLOYMENT_CHECKLIST.md`** - Deployment checklist

---

## 🚀 Quick Deployment Overview

### Option 1: Automated (Recommended)
```bash
# 1. Upload project to GCP
# 2. SSH into instance
# 3. Run deployment script
chmod +x deploy-gcp.sh
./deploy-gcp.sh
```

### Option 2: Manual
Follow the detailed steps in `DEPLOYMENT_GUIDE.md`

---

## 📋 File Purposes

### `Dockerfile.production`
- Multi-stage production build
- PHP 8.2-FPM base image
- Optimized dependencies installation
- Security hardening
- Health checks configured

**Key Features:**
- Production-only Composer dependencies
- Proper file permissions for www-data
- Minimal image size
- Built-in health checks

### `docker-compose.production.yml`
- Orchestrates 3 services: app (PHP), db (MySQL), nginx
- Production-ready configurations
- Persistent volumes for data
- Health checks for all services
- Automatic restart policies
- Log rotation configured

**Services:**
- **app**: Laravel application (PHP-FPM)
- **db**: MySQL 8.0 database
- **nginx**: Web server (Nginx Alpine)

### `.env.production`
Production environment template with:
- Debug mode disabled
- Production database credentials
- SMTP mail configuration
- Security settings
- Cache configurations

**⚠️ Important:** Must be customized with:
- Real database passwords
- SMTP credentials
- Domain/IP address
- SMS provider credentials

### `deploy-gcp.sh`
Automated deployment script that:
1. Updates system packages
2. Installs Docker & Docker Compose
3. Configures firewall (UFW)
4. Sets up application
5. Builds frontend assets
6. Starts Docker containers
7. Runs Laravel migrations & seeders
8. Configures automated backups
9. Displays deployment information

**Usage:**
```bash
chmod +x deploy-gcp.sh
./deploy-gcp.sh
```

### `docker-compose/nginx/production.conf`
Production Nginx configuration with:
- Security headers
- PHP-FPM integration
- Static asset caching
- File upload size limits
- SSL/HTTPS support (commented, ready to enable)
- Access control for sensitive directories

### `docker-compose/php/production.ini`
PHP production settings:
- OPcache enabled
- Upload limits increased (100MB)
- Error logging configured
- Display errors disabled
- Security enhancements
- Performance optimizations

---

## 🔧 Configuration Steps

### 1. Before Deployment

**Update `.env.production` with:**
```env
APP_URL=http://your-ip-or-domain
DB_PASSWORD=secure_password_here
DB_ROOT_PASSWORD=secure_root_password_here
MAIL_HOST=smtp.gmail.com
MAIL_USERNAME=your-email@gmail.com
MAIL_PASSWORD=your-app-password
```

### 2. After Deployment

**Configure in Application:**
1. Login with default credentials (1234567890 / password)
2. Change admin password
3. Update Settings → General:
   - System name
   - Logo
   - Contact information
4. Configure Settings → Email (SMTP)
5. Configure Settings → SMS (if needed)

---

## 🔒 Security Checklist

- ✅ `APP_DEBUG=false` in production
- ✅ Strong database passwords
- ✅ Firewall configured (ports 22, 80, 443 only)
- ✅ SSL/HTTPS enabled (recommended)
- ✅ Default admin password changed
- ✅ File permissions set correctly
- ✅ Error logs monitored
- ✅ Regular backups configured

---

## 📦 Production Architecture

```
┌─────────────────────────────────────────────┐
│           GCP Compute Engine                │
│                                             │
│  ┌──────────────────────────────────────┐  │
│  │          Nginx Container             │  │
│  │         (Port 80/443)                │  │
│  └──────────────┬───────────────────────┘  │
│                 │                           │
│  ┌──────────────▼───────────────────────┐  │
│  │      PHP-FPM Container               │  │
│  │      (Laravel Application)           │  │
│  └──────────────┬───────────────────────┘  │
│                 │                           │
│  ┌──────────────▼───────────────────────┐  │
│  │      MySQL 8.0 Container             │  │
│  │      (Database)                      │  │
│  └──────────────────────────────────────┘  │
│                                             │
└─────────────────────────────────────────────┘
```

---

## 🔄 Common Operations

### View Logs
```bash
cd /var/www/coachingms
docker compose -f docker-compose.production.yml logs -f
```

### Restart Services
```bash
docker compose -f docker-compose.production.yml restart
```

### Stop Services
```bash
docker compose -f docker-compose.production.yml down
```

### Start Services
```bash
docker compose -f docker-compose.production.yml up -d
```

### Backup Database
```bash
docker exec coachingms-db-prod mysqldump -u root -p coachingms_prod > backup.sql
```

### Update Application
```bash
cd /var/www/coachingms
git pull origin main
docker run --rm -v $(pwd):/app -w /app node:20 bash -c "npm install && npm run build"
docker compose -f docker-compose.production.yml up -d --build
docker exec coachingms-app-prod php artisan migrate --force
docker exec coachingms-app-prod php artisan config:cache
```

---

## 📊 Monitoring

### Check Container Health
```bash
docker compose -f docker-compose.production.yml ps
docker stats
```

### Check System Resources
```bash
htop           # Interactive process viewer
df -h          # Disk usage
free -h        # Memory usage
```

### Check Application Logs
```bash
docker exec coachingms-app-prod tail -f /var/www/storage/logs/laravel.log
```

---

## 🆘 Troubleshooting

### Application Not Accessible
1. Check if containers are running: `docker compose ps`
2. Check logs: `docker compose logs`
3. Check firewall: `sudo ufw status`
4. Test locally: `curl http://localhost`

### Database Connection Issues
1. Verify .env credentials
2. Check database logs: `docker logs coachingms-db-prod`
3. Test connection: `docker exec coachingms-app-prod php artisan tinker`

### 500 Internal Server Error
1. Check Laravel logs: `docker exec coachingms-app-prod tail -f /var/www/storage/logs/laravel.log`
2. Verify permissions: `sudo chown -R www-data:www-data storage bootstrap/cache`
3. Clear cache: `docker exec coachingms-app-prod php artisan cache:clear`

### Out of Disk Space
1. Check usage: `df -h`
2. Clean Docker: `docker system prune -a`
3. Remove old backups: `find /var/www/coachingms/backups -mtime +7 -delete`

---

## 📚 Additional Resources

- **Full Guide**: See `DEPLOYMENT_GUIDE.md`
- **Quick Start**: See `QUICK_START.md`
- **Checklist**: See `DEPLOYMENT_CHECKLIST.md`
- **Laravel Docs**: https://laravel.com/docs
- **Docker Docs**: https://docs.docker.com
- **GCP Docs**: https://cloud.google.com/docs

---

## 💡 Tips for Production

1. **Always backup before updates**
2. **Test changes in staging first**
3. **Monitor logs regularly**
4. **Keep system packages updated**
5. **Use strong passwords**
6. **Enable HTTPS/SSL**
7. **Configure automated backups**
8. **Set up monitoring alerts**
9. **Document any custom changes**
10. **Keep credentials secure**

---

## 📞 Support

**Project Support:**
- Contact your system administrator for support

**For GCP Issues:**
- GCP Support: https://cloud.google.com/support
- GCP Documentation: https://cloud.google.com/docs

---

## 📝 Version Information

- **PHP**: 8.2
- **Laravel**: 11.x
- **MySQL**: 8.0
- **Nginx**: Alpine (latest)
- **Node**: 20 (for building assets)

---

**Last Updated:** November 2024
**Maintainer:** Internal Development Team
