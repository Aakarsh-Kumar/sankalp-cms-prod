# Quick Start Guide - GCP Deployment

## 🚀 For the Impatient (5-Minute Setup)

### Prerequisites:
- GCP instance running Ubuntu 22.04
- SSH access to the instance

### Steps:

1. **Upload Project to GCP:**
   ```bash
   # From your local machine (PowerShell)
   gcloud compute scp --recurse "c:\Users\aakar\Downloads\sankalp-cms-main\sankalp-cms-main" coachingms-production:/tmp/coachingms --zone=YOUR_ZONE
   
   # OR compress and upload
   Compress-Archive -Path "c:\Users\aakar\Downloads\sankalp-cms-main\sankalp-cms-main\*" -DestinationPath "coachingms.zip"
   gcloud compute scp coachingms.zip coachingms-production:~ --zone=YOUR_ZONE
   ```

2. **SSH into GCP Instance:**
   ```bash
   gcloud compute ssh coachingms-production --zone=YOUR_ZONE
   ```

3. **Setup Project:**
   ```bash
   # If uploaded zip
   sudo apt-get install unzip -y
   mkdir -p /var/www/coachingms
   unzip ~/coachingms.zip -d /var/www/coachingms
   
   # If copied directory
   sudo mv /tmp/coachingms /var/www/coachingms
   
   cd /var/www/coachingms
   ```

4. **Run Automated Deployment:**
   ```bash
   chmod +x deploy-gcp.sh
   ./deploy-gcp.sh
   ```

5. **Access Application:**
   ```bash
   # Get your IP
   curl ifconfig.me
   
   # Open in browser: http://YOUR_IP
   # Login: 1234567890 / password
   ```

That's it! 🎉

---

## 📝 What to Configure After Deployment:

1. **Update Environment Variables** (`/var/www/coachingms/.env`):
   - `APP_URL` - Your domain or IP
   - Mail settings (SMTP credentials)
   - SMS credentials (if needed)

2. **Change Default Password**:
   - Login and go to Profile → Change Password

3. **Setup SSL** (Optional):
   ```bash
   sudo certbot certonly --standalone -d your-domain.com
   ```

---

## 🆘 Having Issues?

**Check logs:**
```bash
cd /var/www/coachingms
docker compose -f docker-compose.production.yml logs -f
```

**Restart containers:**
```bash
docker compose -f docker-compose.production.yml restart
```

**Full documentation:** See `DEPLOYMENT_GUIDE.md`

---

## 📞 Support:
- Contact your system administrator for support
