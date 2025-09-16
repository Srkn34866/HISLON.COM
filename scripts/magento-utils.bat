@echo off
REM Windows batch script for Magento utilities

echo === Magento Development Utilities ===
echo 1. Clear Cache
echo 2. Reindex All
echo 3. Deploy Static Content
echo 4. Compile DI
echo 5. Upgrade Database
echo 6. Set Developer Mode
echo 7. Set Production Mode
echo 8. Enable All Modules
echo 9. Flush Cache + Reindex
echo 10. Full Deployment (Production)
echo 0. Exit

set /p option="Select option: "

cd src

if "%option%"=="1" (
    echo Clearing cache...
    php bin/magento cache:clean
    php bin/magento cache:flush
) else if "%option%"=="2" (
    echo Reindexing all...
    php bin/magento indexer:reindex
) else if "%option%"=="3" (
    echo Deploying static content...
    php bin/magento setup:static-content:deploy -f
) else if "%option%"=="4" (
    echo Compiling DI...
    php bin/magento setup:di:compile
) else if "%option%"=="5" (
    echo Upgrading database...
    php bin/magento setup:upgrade
) else if "%option%"=="6" (
    echo Setting developer mode...
    php bin/magento deploy:mode:set developer
) else if "%option%"=="7" (
    echo Setting production mode...
    php bin/magento deploy:mode:set production
) else if "%option%"=="8" (
    echo Enabling all modules...
    php bin/magento module:enable --all
) else if "%option%"=="9" (
    echo Flushing cache and reindexing...
    php bin/magento cache:flush
    php bin/magento indexer:reindex
) else if "%option%"=="10" (
    echo Full production deployment...
    php bin/magento maintenance:enable
    php bin/magento setup:upgrade
    php bin/magento setup:di:compile
    php bin/magento setup:static-content:deploy
    php bin/magento indexer:reindex
    php bin/magento cache:flush
    php bin/magento maintenance:disable
) else if "%option%"=="0" (
    echo Exiting...
    exit /b 0
) else (
    echo Invalid option
)

echo Operation completed!
pause