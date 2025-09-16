FROM php:8.1.33-fpm

# Set PATH environment variable
ENV PATH="/usr/local/bin:$PATH"

# Install system dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    libpng-dev \
    libjpeg62-turbo-dev \
    libfreetype6-dev \
    locales \
    zip \
    jpegoptim optipng pngquant gifsicle \
    vim \
    unzip \
    git \
    curl \
    libzip-dev \
    libicu-dev \
    libxml2-dev \
    libxslt-dev \
    libonig-dev \
    libcurl4-openssl-dev \
    pkg-config \
    libssl-dev \
    default-mysql-client \
    cron \
    supervisor \
    && rm -rf /var/lib/apt/lists/*

# Clear cache
RUN apt-get clean && rm -rf /var/lib/apt/lists/*

# Install PHP extensions required for Magento 2.4.6-p4
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
    pdo_mysql \
    mbstring \
    exif \
    pcntl \
    bcmath \
    gd \
    zip \
    intl \
    xml \
    soap \
    xsl \
    opcache \
    sockets \
    curl

# Install Redis extension
RUN pecl install redis && docker-php-ext-enable redis

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Set working directory
WORKDIR /var/www/html

# Change current user to www-data
USER www-data:www-data

# Copy existing application directory permissions
COPY --chown=www-data:www-data . /var/www/html

# Change back to root for final configurations
USER root

# Add custom PHP configuration
COPY docker/php/php.ini /usr/local/etc/php/php.ini
COPY docker/php/www.conf /usr/local/etc/php-fpm.d/www.conf

# Setup cron for Magento
# COPY docker/php/magento-cron /etc/cron.d/magento-cron
# RUN chmod 0644 /etc/cron.d/magento-cron
# RUN crontab /etc/cron.d/magento-cron

# Create log directory
RUN mkdir -p /var/log/magento && chown -R www-data:www-data /var/log/magento

# Copy supervisor configuration
COPY docker/php/supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# Set PATH environment variable
ENV PATH="/usr/local/bin:$PATH"

# Expose port 9000 for php-fpm
EXPOSE 9000

# Start supervisor
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]