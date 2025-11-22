#!/bin/bash

###############################################################################
# Local Production Build Test Script
# Test your production Docker setup locally before deploying to GCP
###############################################################################

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

echo "=========================================="
echo "  Production Build Test Script"
echo "=========================================="
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    print_error "Docker is not running. Please start Docker and try again."
    exit 1
fi

print_success "Docker is running"

# Check if .env.production exists
if [ ! -f .env.production ]; then
    print_error ".env.production file not found!"
    exit 1
fi

print_success ".env.production found"

# Copy .env.production to .env for testing
print_info "Creating .env for testing..."
cp .env.production .env

# Update APP_URL for localhost
sed -i.bak 's|APP_URL=.*|APP_URL=http://localhost|' .env
print_success "Environment configured for local testing"

# Build frontend assets
print_info "Building frontend assets..."
docker run --rm -v $(pwd):/app -w /app node:20 bash -c "npm install && npm run build"
print_success "Frontend assets built"

# Stop any existing containers
print_info "Stopping existing containers..."
docker compose -f docker-compose.production.yml down 2>/dev/null || true

# Build and start containers
print_info "Building production images..."
docker compose -f docker-compose.production.yml build

print_info "Starting containers..."
docker compose -f docker-compose.production.yml up -d

# Wait for database
print_info "Waiting for database to be ready..."
sleep 15

# Generate app key if needed
print_info "Generating application key..."
docker exec coachingms-app-prod php artisan key:generate --force

# Run migrations
print_info "Running migrations..."
docker exec coachingms-app-prod php artisan migrate --force

# Seed database
print_info "Seeding database..."
docker exec coachingms-app-prod php artisan db:seed --force

# Create storage link
print_info "Creating storage link..."
docker exec coachingms-app-prod php artisan storage:link

# Cache optimization
print_info "Optimizing application..."
docker exec coachingms-app-prod php artisan config:cache
docker exec coachingms-app-prod php artisan route:cache
docker exec coachingms-app-prod php artisan view:cache

# Test application
print_info "Testing application..."
sleep 5

if curl -s http://localhost > /dev/null; then
    print_success "Application is responding!"
else
    print_error "Application is not responding"
    exit 1
fi

echo ""
echo "=========================================="
print_success "Production build test completed!"
echo "=========================================="
echo ""
echo "Access your application at: http://localhost"
echo "Default Login:"
echo "  Username: 1234567890"
echo "  Password: password"
echo ""
echo "Container Status:"
docker compose -f docker-compose.production.yml ps
echo ""
echo "Useful Commands:"
echo "  View logs:    docker compose -f docker-compose.production.yml logs -f"
echo "  Stop:         docker compose -f docker-compose.production.yml down"
echo "  Restart:      docker compose -f docker-compose.production.yml restart"
echo ""
print_warning "Don't forget to restore your original .env file after testing!"
echo "  mv .env.bak .env"
echo ""
