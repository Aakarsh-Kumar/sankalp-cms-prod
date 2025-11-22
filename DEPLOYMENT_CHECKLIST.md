# GCP Deployment Checklist

## Pre-Deployment
- [ ] GCP instance created and accessible
- [ ] Domain purchased (optional)
- [ ] SMTP credentials ready (for emails)
- [ ] SMS provider credentials ready (optional)

## During Deployment
- [ ] Connected to GCP instance via SSH
- [ ] Project files uploaded to `/var/www/coachingms`
- [ ] Deployment script executed (`./deploy-gcp.sh`)
- [ ] All containers running (`docker compose ps`)
- [ ] Application accessible via browser

## Post-Deployment Configuration
- [ ] `.env` file updated with correct values:
  - [ ] `APP_URL` set to your IP/domain
  - [ ] `APP_DEBUG=false`
  - [ ] `APP_ENV=production`
  - [ ] Mail credentials configured
  - [ ] SMS credentials configured (if needed)
- [ ] Default admin password changed
- [ ] Application settings configured (name, logo, contact info)
- [ ] Test email functionality
- [ ] Test SMS functionality (if configured)

## Security
- [ ] Firewall configured (ports 22, 80, 443 open)
- [ ] Strong database passwords set
- [ ] SSL/HTTPS configured (if using domain)
- [ ] Default admin password changed
- [ ] fail2ban installed and configured

## Backup & Monitoring
- [ ] Automated daily backups running (check `/var/www/coachingms/backups`)
- [ ] Backup restoration tested
- [ ] Monitoring tools installed (htop, etc.)
- [ ] Alert system configured (optional)

## Testing
- [ ] Homepage loads correctly
- [ ] Login works with new credentials
- [ ] Student management functional
- [ ] Batch management functional
- [ ] Attendance marking works
- [ ] File uploads work (test materials upload)
- [ ] Email notifications working
- [ ] SMS notifications working (if configured)
- [ ] PDF generation works (student ID cards)

## Optional Enhancements
- [ ] Domain DNS configured
- [ ] SSL certificate installed (Let's Encrypt)
- [ ] CDN configured (Cloud CDN)
- [ ] Redis cache configured
- [ ] Queue workers configured
- [ ] Monitoring dashboard setup (Grafana/Prometheus)

## Documentation
- [ ] Deployment details documented
- [ ] Admin credentials stored securely
- [ ] Database credentials stored securely
- [ ] Backup procedures documented
- [ ] Team trained on management panel

## Final Steps
- [ ] Test complete user workflow
- [ ] Performance testing completed
- [ ] Mobile responsiveness verified
- [ ] Browser compatibility tested
- [ ] Load testing performed (optional)
- [ ] Documentation shared with team
- [ ] Go-live announcement prepared

---

## Post-Launch Monitoring (First 24 Hours)
- [ ] Check logs every 2 hours
- [ ] Monitor resource usage (CPU, Memory, Disk)
- [ ] Verify automated backups executed
- [ ] Test all critical features
- [ ] Monitor for errors or crashes
- [ ] Check email delivery
- [ ] Verify user registrations working

---

## Weekly Maintenance
- [ ] Review logs for errors
- [ ] Check backup integrity
- [ ] Monitor disk space
- [ ] Update dependencies if needed
- [ ] Review security patches
- [ ] Check performance metrics

---

**Deployment Date:** _______________
**Deployed By:** _______________
**Instance IP:** _______________
**Domain:** _______________
**Notes:** _______________________________________________
