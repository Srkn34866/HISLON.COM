#!/bin/bash

# Load environment variables
set -a
source .env
set +a

echo "=== Magento Development Utilities ==="
echo "1. Clear Cache"
echo "2. Reindex All"
echo "3. Deploy Static Content"
echo "4. Compile DI"
echo "5. Upgrade Database"
echo "6. Set Developer Mode"
echo "7. Set Production Mode"
echo "8. Enable All Modules"
echo "9. Flush Cache + Reindex"
echo "10. Full Deployment (Production)"
echo "0. Exit"

read -p "Select option: " option

cd src

case $option in
    1)
        echo "Clearing cache..."
        php bin/magento cache:clean
        php bin/magento cache:flush
        ;;
    2)
        echo "Reindexing all..."
        php bin/magento indexer:reindex
        ;;
    3)
        echo "Deploying static content..."
        php bin/magento setup:static-content:deploy -f
        ;;
    4)
        echo "Compiling DI..."
        php bin/magento setup:di:compile
        ;;
    5)
        echo "Upgrading database..."
        php bin/magento setup:upgrade
        ;;
    6)
        echo "Setting developer mode..."
        php bin/magento deploy:mode:set developer
        ;;
    7)
        echo "Setting production mode..."
        php bin/magento deploy:mode:set production
        ;;
    8)
        echo "Enabling all modules..."
        php bin/magento module:enable --all
        ;;
    9)
        echo "Flushing cache and reindexing..."
        php bin/magento cache:flush
        php bin/magento indexer:reindex
        ;;
    10)
        echo "Full production deployment..."
        php bin/magento maintenance:enable
        php bin/magento setup:upgrade
        php bin/magento setup:di:compile
        php bin/magento setup:static-content:deploy
        php bin/magento indexer:reindex
        php bin/magento cache:flush
        php bin/magento maintenance:disable
        ;;
    0)
        echo "Exiting..."
        exit 0
        ;;
    *)
        echo "Invalid option"
        ;;
esac

echo "Operation completed!"