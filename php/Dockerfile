FROM php:8.3.37-fpm-bookworm

RUN php -r 'exit(PHP_VERSION_ID >= 80337 && PHP_VERSION_ID < 80400 ? 0 : 1);' && php-fpm -t

RUN printf '%s\n' \
        'expose_php = 0' \
        'session.upload_progress.enabled = 0' \
        'cgi.fix_pathinfo = 0' \
        'allow_url_include = 0' \
        'display_errors = 0' \
        'display_startup_errors = 0' \
        'log_errors = 1' \
        'session.use_strict_mode = 1' \
        'session.cookie_httponly = 1' \
        > /usr/local/etc/php/conf.d/zz-rtc-security.ini \
    && printf '[www]\npm.max_requests = 500\n' > /usr/local/etc/php-fpm.d/zzz-rtc-hardening.conf

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates git unzip libpng-dev libjpeg-dev libfreetype6-dev libxml2-dev libzip-dev \
    libicu-dev g++ libxslt1-dev libwebp-dev libonig-dev libcurl4-openssl-dev \
    locales \
    && sed -i '/^# *en_AU.UTF-8 UTF-8/s/^# *//' /etc/locale.gen \
    && locale-gen en_AU.UTF-8 \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install gd mbstring mysqli pdo pdo_mysql zip intl opcache soap xsl exif curl \
    && rm -rf /var/lib/apt/lists/* \
    && php -r 'exit(PHP_VERSION_ID >= 80337 && PHP_VERSION_ID < 80400 ? 0 : 1);' \
    && php-fpm -t

# Enable recommended PHP settings for Moodle
RUN echo "zend.exception_ignore_args=1" >> /usr/local/etc/php/conf.d/moodle.ini \
    && echo "max_input_vars=5000" >> /usr/local/etc/php/conf.d/moodle.ini

# Set working directory
WORKDIR /var/www/html

# Fix permissions for Moodle
RUN chown -R www-data:www-data /var/www/html
