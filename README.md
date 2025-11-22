# Sankalp CMS - Coaching Management System

## About

Sankalp CMS is a comprehensive coaching institute management platform designed to streamline educational operations. This guide walks you through the installation and configuration process for both Docker-based and traditional local environments.

## Key Features

### User & Role Management
- Flexible role-based access control system
- Granular permission management
- Support for multiple user types (Admin and Teacher roles)

### Student Administration
- Efficient batch allocation and management
- Customizable student data fields
- Digital ID card generation (Admin-exclusive feature)

### Batch & Course Management
- Complete course lifecycle management
- Batch scheduling with instructor assignment
- Class timing and day configuration
- Teacher allocation per batch

### Attendance Tracking
- Automated class schedule creation on weekly basis
- Real-time attendance dashboard for students and instructors
- Teacher-controlled attendance marking interface
- Administrative oversight and reporting

### Communication System
- Integrated SMS notification platform
- Individual student messaging capability
- Bulk messaging for entire batches
- Automated alerts and reminders

### Learning Resources
- Centralized material repository
- Batch-specific resource allocation
- Student access to course materials
- File management and organization

### Lead & Inquiry Management
- Prospect tracking system
- Flexible lead data fields
- Status workflow management
- Follow-up and conversion tracking

### System Configuration
Comprehensive settings panel for:
- Organization details (name, branding, contact information)
- Social media integration
- SMTP email configuration
- SMS gateway credentials

### User Profile
Self-service profile management including:
- Personal details (name, contact information)
- Security settings (password management)
- Profile customization (avatar upload)

---

## System Requirements

### Prerequisites
Ensure the following are installed on your system:

- **PHP**: Version 8.3 or above
- **Composer**: Latest stable version
- **npm**: Node package manager
- **MySQL**: Version 8.0 or MariaDB equivalent
- **Git**: Version control system

### Server Specifications
The application requires a server environment with:

**PHP Configuration:**
- Version 8.3 or higher
- Required extensions: BCMath, Ctype, Fileinfo, JSON, Mbstring, PDO, GD, Zip, PDO MySQL

**Database:**
- MySQL 8.0+ or MariaDB

**Web Server:**
- Apache or Nginx

**Additional Tools:**
- Composer dependency manager

---

## Installation Guide

Choose your preferred installation method:

### Method 1: Native Installation (Without Docker)

#### Step 1: Get the Source Code

```bash
git clone <your-repository-url>
cd sankalp-cms
```

#### Step 2: Install Dependencies

Install both PHP and Node.js dependencies:

```bash
composer install
npm install
npm run build
```

#### Step 3: Environment Configuration

Copy the example environment file and configure it:

```bash
cp .env.example .env
```

#### Step 4: Application Key Generation

Generate a secure application encryption key:

```bash
php artisan key:generate
```

#### Step 5: Database Setup

1. **Connect to MySQL**:

    ```bash
    mysql -u {username} -p
    ```

2. **Create the Database**:

    ```sql
    CREATE DATABASE coaching_management;
    ```

3. **Configure User Permissions**:

    ```sql
    GRANT ALL ON coaching_management.* TO '{your_username}'@'localhost' IDENTIFIED BY '{your_password}';
    ```

4. **Apply and Exit**:

    ```sql
    FLUSH PRIVILEGES;
    EXIT;
    ```

5. **Update Environment Configuration**:

    Edit the `.env` file with your database credentials:

    ```plaintext
    DB_CONNECTION=mysql
    DB_HOST=127.0.0.1
    DB_PORT=3306
    DB_DATABASE=coaching_management
    DB_USERNAME={your_username}
    DB_PASSWORD={your_password}
    ```

#### Step 6: Initialize Database

Create database structure and populate with initial data:

```bash
php artisan migrate --seed
```

#### Step 7: Launch Development Server

Start the built-in PHP development server:

```bash
php artisan serve
```

Access the application at: [http://localhost:8000](http://localhost:8000)

---

### Method 2: Docker Installation

#### Step 1: Get the Source Code

```bash
git clone <your-repository-url>
cd sankalp-cms
```

#### Step 2: Quick Setup

Execute the automated setup process:

```bash
sudo make setup
```

#### Step 3: Additional Commands (Optional)

**Dependency Management:**

```bash
sudo make composer-install
sudo make composer-update
sudo make npm-install-build
```

**Permission Configuration:**

```bash
sudo make set-permissions
```

**Security Key Generation:**

```bash
sudo make generate-key
```

**Database Initialization:**

```bash
sudo make migrate-fresh-seed
```

**Environment Setup:**

```bash
sudo make setup-env
```

The application will be accessible at: [http://localhost](http://localhost)

---

## Default Credentials

After seeding the database, use these credentials to access the system:

- **Username**: 1234567890
- **Password**: password

**Security Note**: Change these credentials immediately after first login.

---

## Configuration Notes

- **Environment Variables**: All configuration is managed through the `.env` file
- **Database**: MySQL is the default database. For other databases, modify the `.env` configuration accordingly
- **Storage**: Ensure proper permissions for the `storage` and `bootstrap/cache` directories
