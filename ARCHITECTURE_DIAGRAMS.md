# 🏗️ Sankalp CMS Architecture & Deployment Flow

## 📐 System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                         INTERNET / USERS                             │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                             │ HTTP/HTTPS
                             │
┌────────────────────────────▼────────────────────────────────────────┐
│                    GOOGLE CLOUD PLATFORM                             │
│                                                                       │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │                    GCP Firewall                               │  │
│  │              Allowed Ports: 22, 80, 443                       │  │
│  └────────────────────────┬─────────────────────────────────────┘  │
│                           │                                          │
│  ┌────────────────────────▼─────────────────────────────────────┐  │
│  │              Compute Engine Instance                          │  │
│  │           Ubuntu 22.04 LTS (e2-medium)                        │  │
│  │                                                                │  │
│  │   ┌──────────────────────────────────────────────────────┐   │  │
│  │   │          Docker Network: coachingms-network          │   │  │
│  │   │                                                       │   │  │
│  │   │  ┌────────────────────────────────────────────────┐  │   │  │
│  │   │  │      Nginx Container                           │  │   │  │
│  │   │  │      (coachingms-nginx-prod)                   │  │   │  │
│  │   │  │      Port: 80/443                              │  │   │  │
│  │   │  │                                                 │  │   │  │
│  │   │  │  • Serves static files                         │  │   │  │
│  │   │  │  • Proxies to PHP-FPM                         │  │   │  │
│  │   │  │  • SSL/TLS termination                        │  │   │  │
│  │   │  │  • Security headers                           │  │   │  │
│  │   │  │  • Gzip compression                           │  │   │  │
│  │   │  │  • Static asset caching                       │  │   │  │
│  │   │  └───────────────┬────────────────────────────────┘  │   │  │
│  │   │                  │ FastCGI                           │   │  │
│  │   │  ┌───────────────▼────────────────────────────────┐  │   │  │
│  │   │  │      PHP-FPM Container                         │  │   │  │
│  │   │  │      (coachingms-app-prod)                     │  │   │  │
│  │   │  │      Port: 9000                                │  │   │  │
│  │   │  │                                                 │  │   │  │
│  │   │  │  • Laravel 11 Application                      │  │   │  │
│  │   │  │  • PHP 8.2 with extensions                     │  │   │  │
│  │   │  │  • Business Logic                              │  │   │  │
│  │   │  │  • Authentication & Authorization              │  │   │  │
│  │   │  │  • File Processing                             │  │   │  │
│  │   │  │  • Email & SMS Integration                     │  │   │  │
│  │   │  │  • OPcache enabled                             │  │   │  │
│  │   │  │                                                 │  │   │  │
│  │   │  │  Volumes:                                       │  │   │  │
│  │   │  │  • /var/www/storage (persistent)               │  │   │  │
│  │   │  │  • /var/www/bootstrap/cache                    │  │   │  │
│  │   │  └───────────────┬────────────────────────────────┘  │   │  │
│  │   │                  │ MySQL Protocol                    │   │  │
│  │   │  ┌───────────────▼────────────────────────────────┐  │   │  │
│  │   │  │      MySQL Container                           │  │   │  │
│  │   │  │      (coachingms-db-prod)                      │  │   │  │
│  │   │  │      Port: 3306 (internal)                     │  │   │  │
│  │   │  │                                                 │  │   │  │
│  │   │  │  • MySQL 8.0                                   │  │   │  │
│  │   │  │  • Database: coachingms_prod                   │  │   │  │
│  │   │  │  • Persistent storage                          │  │   │  │
│  │   │  │  • Automated backups                           │  │   │  │
│  │   │  │  • Health checks                               │  │   │  │
│  │   │  │                                                 │  │   │  │
│  │   │  │  Volume:                                        │  │   │  │
│  │   │  │  • db-data (persistent volume)                 │  │   │  │
│  │   │  └────────────────────────────────────────────────┘  │   │  │
│  │   │                                                       │   │  │
│  │   └───────────────────────────────────────────────────────┘   │  │
│  │                                                                │  │
│  │   ┌──────────────────────────────────────────────────────┐   │  │
│  │   │           Host File System                            │   │  │
│  │   │                                                       │   │  │
│  │   │   /var/www/coachingms/                               │   │  │
│  │   │   ├── storage/          (uploaded files, logs)       │   │  │
│  │   │   ├── backups/          (daily DB backups)           │   │  │
│  │   │   ├── ssl/              (SSL certificates)           │   │  │
│  │   │   └── public/           (web root)                   │   │  │
│  │   └──────────────────────────────────────────────────────┘   │  │
│  └────────────────────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────────────────────┘

External Services:
  • SMTP Server (Gmail, etc.) ──► Email Notifications
  • SMS Gateway (AdaReach, etc.) ──► SMS Notifications
  • Browser ──► User Interface
```

---

## 🔄 Request Flow Diagram

```
┌──────────┐
│  Client  │
│ Browser  │
└─────┬────┘
      │ 1. HTTP Request
      │    http://yoursite.com/students
      ▼
┌─────────────────┐
│  Nginx:80/443   │  2. Check if static file?
│  Web Server     │     YES → Serve directly (CSS/JS/Images)
└────────┬────────┘     NO  → Continue
         │ 3. FastCGI Request
         │    /index.php
         ▼
┌─────────────────┐
│   PHP-FPM:9000  │  4. Execute PHP Code
│   Laravel App   │     • Route Matching
└────────┬────────┘     • Middleware (Auth, CSRF)
         │ 5. Query Data    • Controller Logic
         │                  • View Rendering
         ▼
┌─────────────────┐
│  MySQL:3306     │  6. Return Data
│   Database      │
└────────┬────────┘
         │ 7. PHP generates HTML
         │
         ▼
┌─────────────────┐
│   PHP-FPM:9000  │  8. Return HTML
│   Laravel App   │
└────────┬────────┘
         │ 9. Send Response
         ▼
┌─────────────────┐
│  Nginx:80/443   │  10. Add Headers
│  Web Server     │      • Security Headers
└────────┬────────┘      • Compression
         │ 11. HTTP Response
         ▼
┌──────────┐
│  Client  │  12. Render Page
│ Browser  │
└──────────┘
```

---

## 🚀 Deployment Flow Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                    DEPLOYMENT PROCESS                                │
└─────────────────────────────────────────────────────────────────────┘

LOCAL MACHINE                          GCP INSTANCE
─────────────                          ────────────

┌──────────────┐                      ┌──────────────┐
│  Developer   │                      │ GCP Console  │
│   Machine    │                      │   Create VM  │
└──────┬───────┘                      └──────┬───────┘
       │                                     │
       │ 1. Compress Project                 │ 2. Start Instance
       │    (coachingms.zip)                 │    Ubuntu 22.04
       │                                     │
       ▼                                     ▼
┌──────────────┐    3. Upload via gcloud   ┌──────────────┐
│  Project     │────────────────────────────►│   Instance   │
│  Files       │        or Git Clone        │   Running    │
└──────────────┘                            └──────┬───────┘
                                                   │
                                                   │ 4. SSH Connect
                                                   │
                                            ┌──────▼───────┐
                                            │ deploy-gcp.sh│
                                            │   Script     │
                                            └──────┬───────┘
                                                   │
                        ┌──────────────────────────┴────────────────────────────┐
                        │                                                        │
                        ▼                                                        │
              ┌─────────────────┐                                               │
              │ Install Docker  │                                               │
              │ & Dependencies  │                                               │
              └────────┬────────┘                                               │
                       │                                                        │
                       ▼                                                        │
              ┌─────────────────┐                                               │
              │ Configure       │                                               │
              │ Firewall (UFW)  │                                               │
              └────────┬────────┘                                               │
                       │                                                        │
                       ▼                                                        │
              ┌─────────────────┐                                               │
              │ Build Frontend  │                                               │
              │ Assets (npm)    │                                               │
              └────────┬────────┘                                               │
                       │                                                        │
                       ▼                                                        │
              ┌─────────────────┐                                               │
              │ Setup .env      │                                               │
              │ Environment     │                                               │
              └────────┬────────┘                                               │
                       │                                                        │
                       ▼                                                        │
              ┌─────────────────┐                                               │
              │ Build Docker    │                                               │
              │ Images          │                                               │
              └────────┬────────┘                                               │
                       │                                                        │
                       ▼                                                        │
              ┌─────────────────┐                                               │
              │ Start           │                                               │
              │ Containers      │                                               │
              └────────┬────────┘                                               │
                       │                                                        │
              ┌────────┴────────┐                                               │
              │                 │                                               │
    ┌─────────▼─────────┐ ┌─────▼──────┐ ┌──────▼──────┐                     │
    │  Nginx Container  │ │    PHP     │ │   MySQL     │                     │
    │    (Web Server)   │ │  Container │ │  Container  │                     │
    └─────────┬─────────┘ └─────┬──────┘ └──────┬──────┘                     │
              │                 │               │                              │
              └─────────────────┴───────────────┘                              │
                                │                                              │
                                ▼                                              │
                       ┌─────────────────┐                                     │
                       │ Run Laravel     │                                     │
                       │ Migrations      │                                     │
                       └────────┬────────┘                                     │
                                │                                              │
                                ▼                                              │
                       ┌─────────────────┐                                     │
                       │ Seed Database   │                                     │
                       │ (Admin User)    │                                     │
                       └────────┬────────┘                                     │
                                │                                              │
                                ▼                                              │
                       ┌─────────────────┐                                     │
                       │ Optimize        │                                     │
                       │ Laravel Cache   │                                     │
                       └────────┬────────┘                                     │
                                │                                              │
                                ▼                                              │
                       ┌─────────────────┐                                     │
                       │ Setup Cron      │                                     │
                       │ Backups         │                                     │
                       └────────┬────────┘                                     │
                                │                                              │
                                └──────────────────────────────────────────────┘
                                │
                                ▼
                       ┌─────────────────┐
                       │  DEPLOYMENT     │
                       │   COMPLETE!     │
                       │                 │
                       │ Access at:      │
                       │ http://YOUR_IP  │
                       └─────────────────┘
```

---

## 📊 Data Flow Diagram

```
┌────────────────────────────────────────────────────────────────────┐
│                        DATA FLOW                                    │
└────────────────────────────────────────────────────────────────────┘

USER ACTIONS                    APPLICATION                   STORAGE
────────────                   ─────────────                 ─────────

Login Request
     │
     ▼
┌─────────────┐              ┌──────────────┐              ┌──────────┐
│   Browser   │─────────────►│   Laravel    │─────────────►│  MySQL   │
│             │  Credentials │ Auth System  │  Query User  │ Database │
└─────────────┘              └──────────────┘              └──────────┘
     │                              │                             │
     │                              │◄────────────────────────────┘
     │                              │ User Data
     │                              │
     │◄─────────────────────────────┘
     │        Session Token
     │

Add Student
     │
     ▼
┌─────────────┐              ┌──────────────┐              ┌──────────┐
│   Browser   │─────────────►│   Laravel    │─────────────►│  MySQL   │
│   (Form)    │ Student Data │ Controller   │  Insert Row  │ Database │
└─────────────┘              └──────┬───────┘              └──────────┘
     │                              │
     │                              │ Generate ID Card
     │                              ▼
     │                       ┌──────────────┐              ┌──────────┐
     │                       │  PDF Library │─────────────►│  Storage │
     │                       │  (DomPDF)    │  Save PDF    │   /app   │
     │                       └──────────────┘              └──────────┘
     │                              │
     │◄─────────────────────────────┘
     │      Success Message

Upload Material
     │
     ▼
┌─────────────┐              ┌──────────────┐              ┌──────────┐
│   Browser   │─────────────►│   Laravel    │──────┬──────►│  MySQL   │
│  (Upload)   │   File Data  │  Controller  │      │  Meta │ Database │
└─────────────┘              └──────────────┘      │       └──────────┘
     │                              │               │
     │                              ▼               │
     │                       ┌──────────────┐       │       ┌──────────┐
     │                       │  File System │◄──────┘       │  Storage │
     │                       │   Handler    │  Store File   │ /public  │
     │                       └──────────────┘               └──────────┘
     │                              │
     │◄─────────────────────────────┘
     │      File URL

Send SMS
     │
     ▼
┌─────────────┐              ┌──────────────┐              ┌──────────┐
│   Browser   │─────────────►│   Laravel    │─────────────►│  MySQL   │
│  (Message)  │  SMS Details │  Controller  │  Get Phone   │ Database │
└─────────────┘              └──────┬───────┘              └──────────┘
     │                              │           Numbers
     │                              ▼
     │                       ┌──────────────┐              ┌──────────┐
     │                       │ SMS Service  │─────────────►│ External │
     │                       │  (AdaReach)  │  API Call    │   SMS    │
     │                       └──────────────┘              │ Gateway  │
     │                              │                      └──────────┘
     │◄─────────────────────────────┘
     │      Status Response
```

---

## 🔐 Security Layers Diagram

```
┌────────────────────────────────────────────────────────────────────┐
│                      SECURITY ARCHITECTURE                          │
└────────────────────────────────────────────────────────────────────┘

Layer 7: Application      │  • CSRF Protection
         Security         │  • XSS Prevention
                         │  • SQL Injection Prevention (PDO)
                         │  • Input Validation
         ────────────────┼───────────────────────────────────
                         │
Layer 6: Authentication  │  • Laravel Auth
         & Authorization │  • Role-Based Access Control (Spatie)
                         │  • Password Hashing (Bcrypt)
                         │  • Session Management
         ────────────────┼───────────────────────────────────
                         │
Layer 5: Web Server      │  • Security Headers (X-Frame-Options, etc.)
         Security        │  • SSL/TLS Encryption
                         │  • Request Rate Limiting
                         │  • File Upload Restrictions
         ────────────────┼───────────────────────────────────
                         │
Layer 4: Container       │  • Isolated Network
         Security        │  • Non-root User (www-data)
                         │  • Read-only Mounts
                         │  • Resource Limits
         ────────────────┼───────────────────────────────────
                         │
Layer 3: OS Firewall     │  • UFW Enabled
                         │  • Ports 22, 80, 443 Only
                         │  • fail2ban (SSH Protection)
                         │  • Regular Security Updates
         ────────────────┼───────────────────────────────────
                         │
Layer 2: GCP Network     │  • VPC Isolation
         Security        │  • GCP Firewall Rules
                         │  • DDoS Protection
                         │  • Network Monitoring
         ────────────────┼───────────────────────────────────
                         │
Layer 1: Physical        │  • Google Data Center Security
         Security        │  • Redundant Power & Network
                         │  • 24/7 Monitoring
                         │  • Compliance Certifications

         ────────────────────────────────────────────────────
```

---

## 💾 Backup & Recovery Flow

```
┌────────────────────────────────────────────────────────────────────┐
│                    BACKUP STRATEGY                                  │
└────────────────────────────────────────────────────────────────────┘

AUTOMATED DAILY BACKUP (2:00 AM)
────────────────────────────────

        ┌─────────────┐
        │  Cron Job   │
        │  2:00 AM    │
        └──────┬──────┘
               │
               ▼
        ┌─────────────┐
        │  Execute    │
        │ backup.sh   │
        └──────┬──────┘
               │
               ▼
        ┌─────────────┐              ┌──────────────┐
        │  mysqldump  │─────────────►│   Backup     │
        │  Command    │  Export DB   │   File       │
        └─────────────┘              │  /backups/   │
                                     │ db_20231120  │
                                     │   .sql       │
                                     └──────────────┘
               │
               ▼
        ┌─────────────┐
        │  Cleanup    │
        │ Old Backups │
        │ (Keep 7d)   │
        └─────────────┘

RECOVERY PROCESS
────────────────

        ┌─────────────┐
        │  Identify   │
        │  Backup     │
        │   File      │
        └──────┬──────┘
               │
               ▼
        ┌─────────────┐
        │   Stop      │
        │ Application │
        └──────┬──────┘
               │
               ▼
        ┌─────────────┐              ┌──────────────┐
        │   mysql     │◄─────────────│   Backup     │
        │  Import     │  Restore DB  │    File      │
        └──────┬──────┘              └──────────────┘
               │
               ▼
        ┌─────────────┐
        │   Verify    │
        │    Data     │
        └──────┬──────┘
               │
               ▼
        ┌─────────────┐
        │   Start     │
        │ Application │
        └──────┬──────┘
               │
               ▼
        ┌─────────────┐
        │    Test     │
        │ Functionality│
        └─────────────┘
```

---

## 🎯 Deployment Decision Tree

```
START DEPLOYMENT
       │
       ▼
   ┌─────────┐
   │ Do you  │ No    → Read DEPLOYMENT_GUIDE.md
   │ have    │         Prepare instance
   │ GCP VM? │
   └────┬────┘
        │ Yes
        ▼
   ┌─────────┐
   │ Docker  │ No    → Use deploy-gcp.sh
   │installed│         (Installs Docker)
   └────┬────┘
        │ Yes
        ▼
   ┌─────────┐
   │ Tested  │ No    → Run test-production-build.sh
   │locally? │         (Optional but recommended)
   └────┬────┘
        │ Yes/Skip
        ▼
   ┌─────────┐
   │ Have    │ No    → Use Quick Start method
   │ time?   │         (15 minutes)
   └────┬────┘
        │ Yes
        ▼
   ┌─────────┐
   │ Want    │ Yes   → Follow DEPLOYMENT_GUIDE.md
   │details? │         Manual Method
   └────┬────┘
        │ No
        ▼
   Use deploy-gcp.sh
   (Automated)
        │
        ▼
   DEPLOYMENT COMPLETE
        │
        ▼
   ┌─────────┐
   │ Have a  │ Yes   → Setup SSL/HTTPS
   │ domain? │         Follow SSL section
   └────┬────┘
        │ No
        ▼
   Use IP address
        │
        ▼
   Configure .env
   Change password
   Test features
        │
        ▼
   GO LIVE! 🎉
```

---

## 📱 User Journey Flow

```
NEW USER                    TEACHER                         ADMIN
────────                   ────────                        ─────

    │                          │                              │
    │ Register/Login           │ Login                        │ Login
    ▼                          ▼                              ▼
┌─────────┐              ┌─────────┐                    ┌─────────┐
│Dashboard│              │Dashboard│                    │Dashboard│
└────┬────┘              └────┬────┘                    └────┬────┘
     │                         │                              │
     │View                     │Mark                          │Manage
     │Schedule                 │Attendance                    │Everything
     │                         │                              │
     ▼                         ▼                              ├─►Users
┌─────────┐              ┌─────────┐                    ├─►Students
│Classes  │              │Student  │                    ├─►Teachers
│Schedule │              │List     │                    ├─►Batches
└────┬────┘              └────┬────┘                    ├─►Courses
     │                         │                              ├─►Leads
     │View                     │Take                          ├─►Materials
     │Materials                │Attendance                    ├─►Settings
     │                         │                              ├─►Reports
     ▼                         ▼                              │
┌─────────┐              ┌─────────┐                    └─────────┐
│Download │              │View     │                              │
│Resources│              │Reports  │                              │
└─────────┘              └─────────┘                              ▼
                                                            ┌─────────┐
                                                            │Analytics│
                                                            └─────────┘
```

---

## 🔄 Update & Maintenance Flow

```
ROUTINE MAINTENANCE
───────────────────

Weekly Check
     │
     ▼
┌─────────────┐
│ Check Logs  │
│ for Errors  │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   Verify    │
│   Backups   │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ Monitor     │
│ Resources   │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  Security   │
│  Updates    │
└─────────────┘

APPLICATION UPDATE
──────────────────

New Version
     │
     ▼
┌─────────────┐
│  Backup     │
│  Database   │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  git pull   │
│   origin    │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   Build     │
│  Assets     │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   Rebuild   │
│  Containers │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│    Run      │
│ Migrations  │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│    Test     │
│ Application │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   Monitor   │
│   for 24h   │
└─────────────┘
```

---

**For more detailed information, refer to the documentation files:**
- Architecture: `DEPLOYMENT_README.md`
- Setup: `DEPLOYMENT_GUIDE.md`
- Quick Reference: `GCP_DEPLOYMENT_SUMMARY.md`
