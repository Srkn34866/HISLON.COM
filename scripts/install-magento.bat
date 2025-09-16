@echo off
REM Windows batch script for Magento installation

echo === Magento 2.4.6-p4 Installation Script ===
echo Starting Magento installation process...

REM Load environment variables from .env file
for /f "tokens=1,2 delims==" %%a in (.env) do (
    if not "%%a"=="" if not "%%a:~0,1%"=="#" set %%a=%%b
)

echo Setting up Composer authentication...
composer global config http-basic.repo.magento.com %COMPOSER_MAGENTO_USERNAME% %COMPOSER_MAGENTO_PASSWORD%

REM Create project directory if it doesn't exist
if not exist "src" (
    echo Creating src directory...
    mkdir src
)

cd src

REM Download Magento if not already present
if not exist "composer.json" (
    echo Downloading Magento %MAGENTO_VERSION%...
    composer create-project --repository-url=https://repo.magento.com/ magento/project-community-edition=%MAGENTO_VERSION% . --no-install
)

REM Install dependencies
echo Installing Composer dependencies...
composer install

REM Install Magento
echo Installing Magento...
php bin/magento setup:install ^
    --base-url=%BASE_URL% ^
    --db-host=%DB_HOST% ^
    --db-name=%DB_NAME% ^
    --db-user=%DB_USER% ^
    --db-password=%DB_PASS% ^
    --admin-firstname=%ADMIN_FIRSTNAME% ^
    --admin-lastname=%ADMIN_LASTNAME% ^
    --admin-email=%ADMIN_EMAIL% ^
    --admin-user=%ADMIN_USERNAME% ^
    --admin-password=%ADMIN_PASSWORD% ^
    --language=en_US ^
    --currency=USD ^
    --timezone=America/Chicago ^
    --use-rewrites=1 ^
    --backend-frontname=%BACKEND_FRONTNAME% ^
    --search-engine=elasticsearch7 ^
    --elasticsearch-host=%ELASTICSEARCH_HOST% ^
    --elasticsearch-port=%ELASTICSEARCH_PORT% ^
    --cache-backend=redis ^
    --cache-backend-redis-server=%REDIS_HOST% ^
    --cache-backend-redis-port=%REDIS_PORT% ^
    --page-cache=redis ^
    --page-cache-redis-server=%REDIS_HOST% ^
    --page-cache-redis-port=%REDIS_PORT% ^
    --session-save=redis ^
    --session-save-redis-host=%REDIS_HOST% ^
    --session-save-redis-port=%REDIS_PORT% ^
    --amqp-host=%RABBITMQ_HOST% ^
    --amqp-port=%RABBITMQ_PORT% ^
    --amqp-user=%RABBITMQ_USER% ^
    --amqp-password=%RABBITMQ_PASS% ^
    --consumers-wait-for-messages=0

REM Configure Magento
echo Configuring Magento...

REM Enable developer mode for development
php bin/magento deploy:mode:set developer

REM Disable cache for development
php bin/magento cache:disable

REM Set indexers to update on save for development
php bin/magento indexer:set-mode schedule

REM Ask for sample data installation
set /p install_sample_data="Do you want to install sample data? (y/n): "
if /i "%install_sample_data%"=="y" (
    echo Installing sample data...
    php bin/magento sampledata:deploy
    php bin/magento setup:upgrade
)

REM Final setup
echo Running final setup...
php bin/magento setup:upgrade
php bin/magento setup:di:compile
php bin/magento setup:static-content:deploy -f
php bin/magento indexer:reindex
php bin/magento cache:flush

echo === Installation Complete ===
echo Magento is now installed and configured!
echo.
echo Access URLs:
echo Frontend: %BASE_URL%
echo Backend: %BASE_URL%%BACKEND_FRONTNAME%
echo.
echo Admin Credentials:
echo Username: %ADMIN_USERNAME%
echo Password: %ADMIN_PASSWORD%
echo.
echo Services:
echo Elasticsearch: http://localhost:9200
echo RabbitMQ Management: http://localhost:15672 (magento/magento)
echo Redis: localhost:6379

pause