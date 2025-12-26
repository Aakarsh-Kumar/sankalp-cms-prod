# GitHub Actions Deployment Guide

This project uses GitHub Actions for automated deployment to GCP.

## Workflows

### 1. Deploy to Production (`deploy-production.yml`)
- **Triggered by**: Push to `main` branch or manual trigger
- **What it does**:
  - Pulls latest code on the server
  - Installs dependencies
  - Runs database migrations
  - Clears and rebuilds caches
  - Restarts the application
  - Performs health check

### 2. Build and Test (`test.yml`)
- **Triggered by**: Pull requests and pushes to `main`
- **What it does**:
  - Runs PHPUnit tests
  - Checks code style
  - Validates the build

## Setup Instructions

### Step 1: Generate SSH Key for GitHub Actions

On your local machine, generate a new SSH key pair:

```bash
# Generate SSH key (don't set a passphrase - just press Enter)
ssh-keygen -t ed25519 -f ~/.ssh/github_actions_deploy -C "github-actions"
```

This creates two files:
- `~/.ssh/github_actions_deploy` (private key)
- `~/.ssh/github_actions_deploy.pub` (public key)

### Step 2: Add Public Key to GCP Server

Copy the public key to your GCP server:

```bash
# Display the public key
cat ~/.ssh/github_actions_deploy.pub

# Copy the output, then SSH to your server
ssh studycirclesankalp@dashboard.sankalpstudycircle.com

# On the server, add the public key
echo "YOUR_PUBLIC_KEY_HERE" >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys

# Test the connection from your local machine
ssh -i ~/.ssh/github_actions_deploy studycirclesankalp@dashboard.sankalpstudycircle.com
```

### Step 3: Add Secrets to GitHub Repository

Go to your GitHub repository:
1. Navigate to **Settings** → **Secrets and variables** → **Actions**
2. Click **New repository secret**
3. Add the following secrets:

#### Required Secrets:

**GCP_SSH_PRIVATE_KEY**
- Value: Content of `~/.ssh/github_actions_deploy` (private key)
- How to get:
  ```bash
  cat ~/.ssh/github_actions_deploy
  ```
- Copy the entire content including `-----BEGIN OPENSSH PRIVATE KEY-----` and `-----END OPENSSH PRIVATE KEY-----`

**GCP_HOST**
- Value: `dashboard.sankalpstudycircle.com`
- Or use the IP: `34.131.168.115`

**GCP_USER**
- Value: `studycirclesankalp`

### Step 4: Configure GitHub Repository Settings

1. Go to **Settings** → **Actions** → **General**
2. Under "Workflow permissions":
   - Select "Read and write permissions"
   - Check "Allow GitHub Actions to create and approve pull requests"
3. Click **Save**

### Step 5: Push the Workflow Files

```bash
# Add the workflow files
git add .github/workflows/

# Commit the changes
git commit -m "Add GitHub Actions workflows for deployment"

# Push to GitHub
git push origin main
```

### Step 6: Monitor the Deployment

1. Go to your GitHub repository
2. Click on the **Actions** tab
3. You should see the "Deploy to Production" workflow running
4. Click on it to see the progress

## Manual Deployment

You can manually trigger a deployment:

1. Go to **Actions** tab
2. Select "Deploy to Production" workflow
3. Click **Run workflow** button
4. Select the `main` branch
5. Click **Run workflow**

## Troubleshooting

### If deployment fails with SSH errors:

```bash
# On your local machine, test the SSH connection
ssh -i ~/.ssh/github_actions_deploy studycirclesankalp@dashboard.sankalpstudycircle.com

# If it works locally but not in GitHub Actions, verify:
# 1. The private key is correctly added to GitHub Secrets
# 2. The key doesn't have a passphrase
# 3. The public key is in ~/.ssh/authorized_keys on the server
```

### If health check fails:

The workflow waits 10 seconds after restart and then checks if the site is responding. If this fails:
- Check if the application is actually running: `docker ps`
- Check logs: `docker logs coachingms-app-prod`
- Manually verify the site is accessible

### View deployment logs on server:

```bash
# SSH to your server
ssh studycirclesankalp@dashboard.sankalpstudycircle.com

# Check Docker logs
docker logs coachingms-app-prod --tail 100

# Check Laravel logs
docker exec coachingms-app-prod tail -100 storage/logs/laravel.log
```

## Workflow Features

### Automatic Deployment
- Every push to `main` automatically deploys to production
- No manual SSH or commands needed

### Safe Deployment
- Runs migrations automatically
- Clears and rebuilds caches
- Restarts the application gracefully
- Performs health check after deployment

### Rollback
If deployment fails, you can rollback:

```bash
# SSH to server
ssh studycirclesankalp@dashboard.sankalpstudycircle.com
cd /var/www/coachingms

# Rollback to previous commit
git reset --hard HEAD~1

# Restart services
docker compose -f docker-compose.production.yml restart app
```

## Security Notes

- **Never commit** the private key to the repository
- Store all sensitive data in GitHub Secrets
- The private key should not have a passphrase (required for automated deployments)
- Regularly rotate SSH keys for security

## Next Steps

After setup is complete:
1. Make a small change to your code
2. Commit and push to `main`
3. Watch the automatic deployment in the Actions tab
4. Verify the changes are live on your site

---

**Note**: The first deployment might take a bit longer as GitHub Actions sets up the environment. Subsequent deployments will be faster.
