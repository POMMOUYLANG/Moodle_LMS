FROM php:8.3.37-apache-bookworm

RUN php -r 'exit(PHP_VERSION_ID >= 80337 && PHP_VERSION_ID < 80400 ? 0 : 1);'

# Install required packages and PHP extensions for Moodle
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpng-dev libjpeg-dev libfreetype6-dev \
    libxml2-dev libzip-dev zip unzip git \
    libicu-dev g++ mariadb-client curl libcurl4-openssl-dev && \
    docker-php-ext-configure gd --with-freetype --with-jpeg && \
    docker-php-ext-install gd intl mysqli pdo pdo_mysql zip opcache curl && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Enable Apache modules
RUN a2enmod rewrite ssl headers

# Set the document root to Moodle
ENV APACHE_DOCUMENT_ROOT /var/www/html

# Configure Apache to use the new document root
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# Copy PHP configuration (optional)
COPY php-config/moodle.ini /usr/local/etc/php/conf.d/moodle.ini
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
        'max_input_nesting_level = 64' \
        > /usr/local/etc/php/conf.d/zz-rtc-security.ini \
    && printf '%s\n' \
        'ServerTokens Prod' \
        'ServerSignature Off' \
        'TraceEnable Off' \
        '<IfModule mpm_prefork_module>' \
        '    MaxConnectionsPerChild 500' \
        '</IfModule>' \
        > /etc/apache2/conf-enabled/zz-rtc-hardening.conf
COPY docker/start-moodle.sh /usr/local/bin/start-moodle.sh
RUN chmod +x /usr/local/bin/start-moodle.sh

# Fix permissions for Moodle.
RUN mkdir -p /var/moodledata && \
    chown -R www-data:www-data /var/www/html /var/moodledata && \
    chmod -R 755 /var/www/html /var/moodledata && \
    apachectl -t

EXPOSE 80
CMD ["/usr/local/bin/start-moodle.sh"]
