#!/bin/bash

###############################################################################
# Sankalp CMS GCP Deployment Script
# This script automates the deployment process on a fresh GCP instance
###############################################################################

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
PROJECT_DIR="/var/www/coachingms"
REPO_URL=""  # Update with your repository URL
GIT_BRANCH="main"

# Function to print colored messages
print_message() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

###############################################################################
# Step 1: System Update and Dependencies Installation
###############################################################################
install_dependencies() {
    print_message "Updating system packages..."
    sudo apt-get update
    sudo apt-get upgrade -y

    print_message "Installing required dependencies..."
    sudo apt-get install -y \
        apt-transport-https \
        ca-certificates \
        curl \
        gnupg \
        lsb-release \
        git \
        unzip \
        software-properties-common \
        ufw \
        fail2ban
}

###############################################################################
# Step 2: Install Docker
###############################################################################
install_docker() {
    if command_exists docker; then
        print_warning "Docker is already installed. Skipping..."
        return
    fi

    print_message "Installing Docker..."
    
    # Add Docker's official GPG key
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

    # Set up the stable repository
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

    # Install Docker Engine
    sudo apt-get update
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

    # Add current user to docker group
    sudo usermod -aG docker $USER

    print_message "Docker installed successfully!"
}

###############################################################################
# Step 3: Configure Firewall
###############################################################################
configure_firewall() {
    print_message "Configuring firewall..."
    
    sudo ufw --force enable
    sudo ufw default deny incoming
    sudo ufw default allow outgoing
    sudo ufw allow ssh
    sudo ufw allow 80/tcp
    sudo ufw allow 443/tcp
    
    print_message "Firewall configured successfully!"
}

###############################################################################
# Step 4: Clone or Update Repository
###############################################################################
setup_repository() {
    if [ -d "$PROJECT_DIR" ]; then
        print_warning "Project directory exists. Updating..."
        cd $PROJECT_DIR
        git pull origin $GIT_BRANCH
    else
        print_message "Cloning repository..."
        sudo mkdir -p /var/www
        sudo chown -R $USER:$USER /var/www
        git clone -b $GIT_BRANCH $REPO_URL $PROJECT_DIR
        cd $PROJECT_DIR
    fi
}

###############################################################################
# Step 5: Environment Configuration
###############################################################################
configure_environment() {
    print_message "Configuring environment..."
    
    cd $PROJECT_DIR

    if [ ! -f .env ]; then
        if [ -f .env.production ]; then
            cp .env.production .env
            print_warning "Please edit .env file with your actual configuration!"
            print_warning "Update: APP_URL, database passwords, mail settings, etc."
        else
            print_error ".env.production file not found!"
            exit 1
        fi
    fi

    # Generate secure passwords if not set
    if grep -q "CHANGE_THIS_SECURE_PASSWORD" .env; then
        print_warning "Generating secure database passwords..."
        DB_PASS=$(openssl rand -base64 32)
        ROOT_PASS=$(openssl rand -base64 32)
        sed -i "s/DB_PASSWORD=CHANGE_THIS_SECURE_PASSWORD/DB_PASSWORD=$DB_PASS/" .env
        sed -i "s/DB_ROOT_PASSWORD=CHANGE_THIS_ROOT_PASSWORD/DB_ROOT_PASSWORD=$ROOT_PASS/" .env
        print_message "Database passwords generated. Check .env file."
    fi
}

###############################################################################
# Step 6: Build and Start Docker Containers
###############################################################################
start_containers() {
    print_message "Building Docker images..."
    cd $PROJECT_DIR
    
    # Build frontend assets first
    print_message "Building frontend assets..."
    docker run --rm -v $(pwd):/app -w /app node:20 bash -c "npm install && npm run build"
    
    # Start containers
    print_message "Starting Docker containers..."
    docker compose -f docker-compose.production.yml up -d --build
    
    # Wait for database to be ready
    print_message "Waiting for database to be ready..."
    sleep 30
}

###############################################################################
# Step 7: Laravel Setup
###############################################################################
setup_laravel() {
    print_message "Setting up Laravel application..."
    cd $PROJECT_DIR
    
    # Generate application key if not set
    if grep -q "APP_KEY=$" .env || grep -q "APP_KEY=\"\"" .env; then
        print_message "Generating application key..."
        docker exec coachingms-app-prod php artisan key:generate --force --env=production || true
    fi

    # Run migrations
    print_message "Running database migrations..."
    docker exec coachingms-app-prod php artisan migrate --force --env=production || true

    # Seed database
    print_message "Seeding database..."
    docker exec coachingms-app-prod php artisan db:seed --force --env=production || true

    # Clear and cache configuration
    print_message "Optimizing application..."
    docker exec coachingms-app-prod php artisan config:cache --env=production || true
    docker exec coachingms-app-prod php artisan route:cache --env=production || true
    docker exec coachingms-app-prod php artisan view:cache --env=production || true

    # Create storage link
    print_message "Creating storage link..."
    docker exec coachingms-app-prod php artisan storage:link --env=production || true

    # Set permissions
    print_message "Setting proper permissions..."
    sudo chown -R www-data:www-data $PROJECT_DIR/storage $PROJECT_DIR/bootstrap/cache
    sudo chmod -R 775 $PROJECT_DIR/storage $PROJECT_DIR/bootstrap/cache
}

###############################################################################
# Step 8: Setup Backup Cron Job
###############################################################################
setup_backup() {
    print_message "Setting up automated backups..."
    
    # Create backup script
    cat > $PROJECT_DIR/backup.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/var/www/coachingms/backups"
DATE=$(date +%Y%m%d_%H%M%S)
mkdir -p $BACKUP_DIR

# Backup database
docker exec coachingms-db-prod mysqldump -u root -p${DB_ROOT_PASSWORD} coachingms_prod > $BACKUP_DIR/db_backup_$DATE.sql

# Keep only last 7 days of backups
find $BACKUP_DIR -name "db_backup_*.sql" -mtime +7 -delete

echo "Backup completed: db_backup_$DATE.sql"
EOF
    
    chmod +x $PROJECT_DIR/backup.sh
    
    # Add to crontab (daily at 2 AM)
    (crontab -l 2>/dev/null; echo "0 2 * * * $PROJECT_DIR/backup.sh") | crontab -
    
    print_message "Backup cron job configured!"
}

###############################################################################
# Step 9: Display Information
###############################################################################
display_info() {
    echo ""
    echo "========================================================================"
    echo -e "${GREEN}Deployment completed successfully!${NC}"
    echo "========================================================================"
    echo ""
    echo "Application URL: http://$(curl -s ifconfig.me)"
    echo ""
    echo "Default Login Credentials:"
    echo "  Username: 1234567890"
    echo "  Password: password"
    echo ""
    echo "Important Next Steps:"
    echo "  1. Edit .env file: nano $PROJECT_DIR/.env"
    echo "  2. Update APP_URL with your domain or IP"
    echo "  3. Configure mail settings (MAIL_* variables)"
    echo "  4. Change default admin password after first login"
    echo "  5. Configure SSL certificate for HTTPS (optional)"
    echo ""
    echo "Useful Commands:"
    echo "  - View logs: docker compose -f docker-compose.production.yml logs -f"
    echo "  - Restart: docker compose -f docker-compose.production.yml restart"
    echo "  - Stop: docker compose -f docker-compose.production.yml down"
    echo "  - Start: docker compose -f docker-compose.production.yml up -d"
    echo ""
    echo "Database Backup Location: $PROJECT_DIR/backups"
    echo "========================================================================"
}

###############################################################################
# Main Execution
###############################################################################
main() {
    print_message "Starting CoachingMS deployment on GCP..."
    
    install_dependencies
    install_docker
    configure_firewall
    setup_repository
    configure_environment
    start_containers
    setup_laravel
    setup_backup
    display_info
    
    print_message "Deployment script completed!"
    print_warning "Please log out and log back in for Docker group changes to take effect."
}

# Run main function
main
