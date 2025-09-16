#!/bin/bash

# Load environment variables
set -a
source .env
set +a

echo "=== Magento 2.4.6-p4 Installation Script ==="
echo "Starting Magento installation process..."

# Set Composer authentication
echo "Setting up Composer authentication..."
composer global config http-basic.repo.magento.com $COMPOSER_MAGENTO_USERNAME $COMPOSER_MAGENTO_PASSWORD

# Create project directory if it doesn't exist
if [ ! -d "src" ]; then
    echo "Creating src directory..."
    mkdir -p src
fi

cd src

# Download Magento if not already present
if [ ! -f "composer.json" ]; then
    echo "Downloading Magento $MAGENTO_VERSION..."
    composer create-project --repository-url=https://repo.magento.com/ magento/project-community-edition=$MAGENTO_VERSION . --no-install
fi

# Install dependencies
echo "Installing Composer dependencies..."
composer install

# Set proper permissions
echo "Setting file permissions..."
find var generated vendor pub/static pub/media app/etc -type f -exec chmod g+w {} +
find var generated vendor pub/static pub/media app/etc -type d -exec chmod g+ws {} +
chown -R www-data:www-data .
chmod u+x bin/magento

# Install Magento
echo "Installing Magento..."
php bin/magento setup:install \
    --base-url=$BASE_URL \
    --db-host=$DB_HOST \
    --db-name=$DB_NAME \
    --db-user=$DB_USER \
    --db-password=$DB_PASS \
    --admin-firstname=$ADMIN_FIRSTNAME \
    --admin-lastname=$ADMIN_LASTNAME \
    --admin-email=$ADMIN_EMAIL \
    --admin-user=$ADMIN_USERNAME \
    --admin-password=$ADMIN_PASSWORD \
    --language=en_US \
    --currency=USD \
    --timezone=America/Chicago \
    --use-rewrites=1 \
    --backend-frontname=$BACKEND_FRONTNAME \
    --search-engine=elasticsearch7 \
    --elasticsearch-host=$ELASTICSEARCH_HOST \
    --elasticsearch-port=$ELASTICSEARCH_PORT \
    --cache-backend=redis \
    --cache-backend-redis-server=$REDIS_HOST \
    --cache-backend-redis-port=$REDIS_PORT \
    --page-cache=redis \
    --page-cache-redis-server=$REDIS_HOST \
    --page-cache-redis-port=$REDIS_PORT \
    --session-save=redis \
    --session-save-redis-host=$REDIS_HOST \
    --session-save-redis-port=$REDIS_PORT \
    --amqp-host=$RABBITMQ_HOST \
    --amqp-port=$RABBITMQ_PORT \
    --amqp-user=$RABBITMQ_USER \
    --amqp-password=$RABBITMQ_PASS \
    --consumers-wait-for-messages=0

# Configure Magento
echo "Configuring Magento..."

# Set production mode (optional, use developer mode for development)
# php bin/magento deploy:mode:set production

# Enable developer mode for development
php bin/magento deploy:mode:set developer

# Disable cache for development
php bin/magento cache:disable

# Set indexers to update on save for development
php bin/magento indexer:set-mode schedule

# Install sample data (optional)
read -p "Do you want to install sample data? (y/n): " install_sample_data
if [[ $install_sample_data == "y" || $install_sample_data == "Y" ]]; then
    echo "Installing sample data..."
    php bin/magento sampledata:deploy
    php bin/magento setup:upgrade
fi

# Final setup
echo "Running final setup..."
php bin/magento setup:upgrade
php bin/magento setup:di:compile
php bin/magento setup:static-content:deploy -f
php bin/magento indexer:reindex
php bin/magento cache:flush

# Set final permissions
echo "Setting final permissions..."
chown -R www-data:www-data .
chmod -R 755 .
chmod -R 777 var/ pub/ generated/

echo "=== Installation Complete ==="
echo "Magento is now installed and configured!"
echo ""
echo "Access URLs:"
echo "Frontend: $BASE_URL"
echo "Backend: ${BASE_URL}${BACKEND_FRONTNAME}"
echo ""
echo "Admin Credentials:"
echo "Username: $ADMIN_USERNAME"
echo "Password: $ADMIN_PASSWORD"
echo ""
echo "Services:"
echo "Elasticsearch: http://localhost:9200"
echo "RabbitMQ Management: http://localhost:15672 (magento/magento)"
echo "Redis: localhost:6379"