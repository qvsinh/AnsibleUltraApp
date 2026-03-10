#!/bin/bash
#################################################### DESCRIPTION ###
# Install services: nginx, php, mysql, vsftpd, supervisor
#################################################### CONFIGURATION ###
UBUNTU_VERSION=24.04
SWAP_MEMORY=2048
PHP_DEFAULT_VERSION=8.3
SUDO_USER=www
SUDO_PASSWORD=sux
DB_USERNAME=udbroot
DB_PASSWORD=pdb8wE3q77SA3Utq7nvmp3A
DB_PASSWORD_ROOT=pdb8wE3q77SA3Utq7nvmp3A26
DB_USERNAME_CLI=cli
DB_PASSWORD_CLI=pdbJIptj1EFQT5pnjTfHBeF
PHP_OPCACHE_ENABLE=0
PHP_ERROR_REPORTING='E_ALL & ~E_DEPRECATED & ~E_STRICT'
PHP_DISPLAY_ERRORS=On
PHP_MEMORY_LIMIT=256M
PHP_UPLOAD_MAX_FILESIZE=1024M
PHP_POST_MAX_SIZE=1024M
PHP_MAX_EXECUTION_TIME=60
PHP_MAX_INPUT_TIME=60
PHP_OPCACHE_INTERNED_STRINGS_BUFFER=64
PHP_OPCACHE_MEMORY_CONSUMPTION=128
PHP_OPCACHE_MAX_ACCELERATED_FILES=65407
PHP_OPCACHE_REVALIDATE_FREQ=300
PHP_OPCACHE_VALIDATE_TIMESTAMPS=1
#RANDOM=$(openssl rand -base64 32|sha256sum|base64|head -c 32
#############################################################


# CHECK IF ALREADY INSTALLED
echo "Checking if services are already installed..."
if command -v nginx &> /dev/null; then
    echo "***********************************************************"
    echo "          SERVICES ALREADY INSTALLED"
    echo "***********************************************************"
    echo ""
    echo "Nginx is already installed on this system."
    echo "Skipping installation to prevent overwriting existing configuration."
    echo ""
    echo "If you want to reinstall, please remove nginx first:"
    echo "  apt-get remove --purge nginx nginx-common"
    echo ""
    echo "***********************************************************"
    exit 0
fi


# OS CHECK
echo "OS check..."
ID=$(grep -oP '(?<=^ID=).+' /etc/os-release | tr -d '"')
VERSION=$(grep -oP '(?<=^VERSION_ID=).+' /etc/os-release | tr -d '"')
if [ "$ID" = "ubuntu" ]; then
    case $VERSION in
        $UBUNTU_VERSION)
            echo "Ubuntu version is OK"
            ;;
        *)
            echo "${bgred}${white}${bold}"
            echo "requires Linux Ubuntu $UBUNTU_VERSION LTS"

            exit 1;
            ;;
    esac
else
    echo "${bgred}${white}${bold}"
    echo "requires Linux Ubuntu $UBUNTU_VERSION LTS"

    exit 1
fi


# ROOT CHECK
echo "Permission check..."
if [ "$(id -u)" = "0" ]; then
    clear
else
    clear
    echo "${bgred}${white}${bold}"
    echo "You have to run script as root. (In AWS use '-s')"
    exit 1
fi


# BASIC SETUP
echo "Base setup..."
apt-get -y update
apt-get -y upgrade
add-apt-repository -y ppa:ondrej/php
add-apt-repository -y ppa:ondrej/nginx
apt-get -y update
apt-get install -y --no-install-recommends \
    apt-utils ca-certificates apt-transport-https \
    software-properties-common build-essential zlib1g-dev openssl curl gnupg git \
    zsh wget rpl zip unzip plocate apache2-utils tmux expect inxi db-util \
    vim nano python3 python3-pip \
    net-tools whois iputils-ping \
    libnginx-mod-http-cache-purge \
    mysql-client quota quotatool acl tree htop btop



echo "SWAP Memory setup..."
# Get current total RAM in MB
TOTAL_RAM_MB=$(free -m | awk '/^Mem:/{print $2}')
echo "Detected RAM: ${TOTAL_RAM_MB}MB"

# Calculate swap size based on RAM
# Rule: RAM <= 2GB -> swap = 2x RAM
#       RAM 2-8GB -> swap = RAM
#       RAM > 8GB -> swap = 8GB or user defined
if [ $TOTAL_RAM_MB -le 2048 ]; then
    SWAP_MEMORY=$((TOTAL_RAM_MB * 2))
    echo "RAM <= 2GB, setting swap to 2x RAM: ${SWAP_MEMORY}MB"
elif [ $TOTAL_RAM_MB -le 8192 ]; then
    SWAP_MEMORY=$TOTAL_RAM_MB
    echo "RAM 2-8GB, setting swap equal to RAM: ${SWAP_MEMORY}MB"
else
    # For RAM > 8GB, use predefined SWAP_MEMORY or default to 8GB
    if [ -z "$SWAP_MEMORY" ] || [ "$SWAP_MEMORY" -eq 2048 ]; then
        SWAP_MEMORY=8192
    fi
    echo "RAM > 8GB, setting swap to: ${SWAP_MEMORY}MB"
fi

# Check if swap file already exists
if [ -f /var/swapFile ]; then
    echo "Swap file already exists, skipping creation..."
else
    echo "Creating ${SWAP_MEMORY}MB swap file..."
    /bin/dd if=/dev/zero of=/var/swapFile bs=1M count=${SWAP_MEMORY}
    chmod 600 /var/swapFile
    /sbin/mkswap /var/swapFile
    /sbin/swapon /var/swapFile
    
    # Add to fstab if not already present
    if ! grep -q "/var/swapFile" /etc/fstab; then
        echo "/var/swapFile none swap sw 0 0" >> /etc/fstab
        echo "Added swap to /etc/fstab for persistence"
    fi
    echo "Swap setup complete!"
fi



echo "Custom CLI configuration..."
shopt -s expand_aliases
alias ll='ls -alF'



echo "root user..."
pam-auth-update --package
mount -o remount,rw /
chmod 640 /etc/shadow
useradd -m -s /bin/bash www
echo "www:$SUDO_PASSWORD"|chpasswd
#add www-data user to sudo, www group
usermod -a -G sudo www
usermod -a -G www www-data



echo "Supervisor setup..."
apt-get -y install supervisor
service supervisor restart



echo "nginx setup..."
apt-get -y install nginx
mkdir /var/www/websites
chown -R www-data:www /var/www/websites
systemctl start nginx.service
systemctl enable nginx.service



echo "Let's Encrypt setup..."
apt-get install -y certbot
apt-get install -y python3-certbot-nginx




echo "php7.4 setup..."
apt-get -y install php7.4-fpm php7.4-common php7.4-curl php7.4-bcmath php7.4-mbstring php7.4-tokenizer \
php7.4-mysql php7.4-sqlite3 php7.4-pgsql php7.4-redis php7.4-memcached php7.4-json php7.4-zip \
php7.4-xml php7.4-soap php7.4-gd php7.4-imagick php7.4-fileinfo php7.4-imap \
php7.4-cli php7.4-opcache php7.4-intl php7.4-dom

PHP_INI=/etc/php/7.4/fpm/conf.d/www.ini
touch $PHP_INI
cat > "$PHP_INI" <<EOF
memory_limit = ${PHP_MEMORY_LIMIT}
upload_max_filesize = ${PHP_UPLOAD_MAX_FILESIZE}
post_max_size = ${PHP_POST_MAX_SIZE}
max_execution_time = ${PHP_MAX_EXECUTION_TIME}
max_input_time = ${PHP_MAX_INPUT_TIME}
error_reporting = ${PHP_ERROR_REPORTING}
display_errors = ${PHP_DISPLAY_ERRORS}
opcache.enable=${PHP_OPCACHE_ENABLE}
opcache.memory_consumption=${PHP_OPCACHE_MEMORY_CONSUMPTION}
opcache.interned_strings_buffer=64
opcache.revalidate_freq=${PHP_OPCACHE_REVALIDATE_FREQ}
opcache.validate_timestamps=${PHP_OPCACHE_VALIDATE_TIMESTAMPS}
opcache.max_accelerated_files=${PHP_OPCACHE_MAX_ACCELERATED_FILES}
opcache.save_comments=1
opcache.fast_shutdown=0
EOF
service php7.4-fpm restart


echo "PHP8.1 setup..."
apt-get -y install php8.1-fpm
apt-get -y install php8.1-common
apt-get -y install php8.1-curl
apt-get -y install php8.1-bcmath
apt-get -y install php8.1-mbstring
apt-get -y install php8.1-tokenizer
apt-get -y install php8.1-mysql
apt-get -y install php8.1-sqlite3
apt-get -y install php8.1-pgsql
apt-get -y install php8.1-redis
apt-get -y install php8.1-zip
apt-get -y install php8.1-xml
apt-get -y install php8.1-soap
apt-get -y install php8.1-gd
apt-get -y install php8.1-imagick
apt-get -y install php8.1-fileinfo
apt-get -y install php8.1-imap
apt-get -y install php8.1-cli
apt-get -y install php8.1-opcache
apt-get -y install php8.1-intl
apt-get -y install php8.1-readline
apt-get -y install php8.1-dom
apt-get -y install php8.1-ldap

PHP_INI=/etc/php/8.1/fpm/conf.d/www.ini
touch $PHP_INI
cat > "$PHP_INI" <<EOF
memory_limit = ${PHP_MEMORY_LIMIT}
upload_max_filesize = ${PHP_UPLOAD_MAX_FILESIZE}
post_max_size = ${PHP_POST_MAX_SIZE}
max_execution_time = ${PHP_MAX_EXECUTION_TIME}
max_input_time = ${PHP_MAX_INPUT_TIME}
error_reporting = ${PHP_ERROR_REPORTING}
display_errors = ${PHP_DISPLAY_ERRORS}
opcache.enable=${PHP_OPCACHE_ENABLE}
opcache.memory_consumption=${PHP_OPCACHE_MEMORY_CONSUMPTION}
opcache.interned_strings_buffer=${PHP_OPCACHE_INTERNED_STRINGS_BUFFER}
opcache.revalidate_freq=${PHP_OPCACHE_REVALIDATE_FREQ}
opcache.validate_timestamps=${PHP_OPCACHE_VALIDATE_TIMESTAMPS}
opcache.max_accelerated_files=${PHP_OPCACHE_MAX_ACCELERATED_FILES}
opcache.save_comments=1
opcache.fast_shutdown=0
EOF
service php8.1-fpm restart




echo "php8.3 setup..."
apt-get -y install php8.3-fpm php8.3-common php8.3-curl php8.3-bcmath php8.3-mbstring php8.3-tokenizer php8.3-mysql php8.3-sqlite3 php8.3-pgsql
apt-get -y install php8.3-redis php8.3-json php8.3-zip php8.3-xml php8.3-soap php8.3-gd php8.3-imagick php8.3-fileinfo php8.3-imap
apt-get -y install php8.3-cli php8.3-opcache php8.3-intl php8.3-readline php8.3-dom
PHP_INI=/etc/php/8.3/fpm/conf.d/www.ini
touch $PHP_INI
cat > "$PHP_INI" <<EOF
memory_limit = ${PHP_MEMORY_LIMIT}
upload_max_filesize = ${PHP_UPLOAD_MAX_FILESIZE}
post_max_size = ${PHP_POST_MAX_SIZE}
max_execution_time = ${PHP_MAX_EXECUTION_TIME}
max_input_time = ${PHP_MAX_INPUT_TIME}
error_reporting = ${PHP_ERROR_REPORTING}
display_errors = ${PHP_DISPLAY_ERRORS}
opcache.enable=${PHP_OPCACHE_ENABLE}
opcache.memory_consumption=${PHP_OPCACHE_MEMORY_CONSUMPTION}
opcache.interned_strings_buffer=${PHP_OPCACHE_INTERNED_STRINGS_BUFFER}
opcache.revalidate_freq=${PHP_OPCACHE_REVALIDATE_FREQ}
opcache.validate_timestamps=${PHP_OPCACHE_VALIDATE_TIMESTAMPS}
opcache.max_accelerated_files=${PHP_OPCACHE_MAX_ACCELERATED_FILES}
opcache.save_comments=1
opcache.fast_shutdown=0
EOF
service php8.3-fpm restart



echo "php8.5 setup..."
apt-get install -y --no-install-recommends \
    php8.5-fpm php8.5-common php8.5-curl php8.5-bcmath php8.5-mbstring \
    php8.5-tokenizer php8.5-mysql php8.5-sqlite3 php8.5-pgsql php8.5-redis \
    php8.5-zip php8.5-xml php8.5-soap php8.5-gd php8.5-imagick php8.5-fileinfo \
    php8.5-imap php8.5-cli php8.5-intl php8.5-readline php8.5-dom

PHP_INI=/etc/php/8.5/fpm/conf.d/www.ini
touch $PHP_INI
cat > "$PHP_INI" <<EOF
memory_limit = ${PHP_MEMORY_LIMIT}
upload_max_filesize = ${PHP_UPLOAD_MAX_FILESIZE}
post_max_size = ${PHP_POST_MAX_SIZE}
max_execution_time = ${PHP_MAX_EXECUTION_TIME}
max_input_time = ${PHP_MAX_INPUT_TIME}
error_reporting = ${PHP_ERROR_REPORTING}
display_errors = ${PHP_DISPLAY_ERRORS}
opcache.enable=${PHP_OPCACHE_ENABLE}
opcache.memory_consumption=${PHP_OPCACHE_MEMORY_CONSUMPTION}
opcache.interned_strings_buffer=${PHP_OPCACHE_INTERNED_STRINGS_BUFFER}
opcache.revalidate_freq=${PHP_OPCACHE_REVALIDATE_FREQ}
opcache.validate_timestamps=${PHP_OPCACHE_VALIDATE_TIMESTAMPS}
opcache.max_accelerated_files=${PHP_OPCACHE_MAX_ACCELERATED_FILES}
opcache.save_comments=1
opcache.fast_shutdown=0
EOF
service php8.5-fpm restart



echo "PHP CLI configuration..."
update-alternatives --set php /usr/bin/php$PHP_DEFAULT_VERSION




echo "Composer setup..."
php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
php composer-setup.php --no-interaction
php -r "unlink('composer-setup.php');"
mv composer.phar /usr/local/bin/composer
composer config --global repo.packagist composer https://packagist.org --no-interaction




echo "MySQL setup..."
apt-get install -y mysql-server
SECURE_MYSQL=$(expect -c "
set timeout 10
spawn mysql_secure_installation
expect \"Press y|Y for Yes, any other key for No:\"
send \"n\r\"
expect \"New password:\"
send \"$DB_PASSWORD_ROOT\r\"
expect \"Re-enter new password:\"
send \"$DB_PASSWORD_ROOT\r\"
expect \"Remove anonymous users? (Press y|Y for Yes, any other key for No)\"
send \"y\r\"
expect \"Disallow root login remotely? (Press y|Y for Yes, any other key for No)\"
send \"y\r\"
expect \"Remove test database and access to it? (Press y|Y for Yes, any other key for No)\"
send \"y\r\"
expect \"Reload privilege tables now? (Press y|Y for Yes, any other key for No) \"
send \"y\r\"
expect eof
")
echo "$SECURE_MYSQL"
/usr/bin/mysql -u root -p$DB_PASSWORD_ROOT <<EOF
use mysql;
CREATE USER '$DB_USERNAME'@'localhost' IDENTIFIED WITH mysql_native_password BY '$DB_PASSWORD';
GRANT ALL PRIVILEGES ON *.* TO '$DB_USERNAME'@'localhost' WITH GRANT OPTION;
CREATE USER '$DB_USERNAME_CLI'@'%' IDENTIFIED WITH mysql_native_password BY '$DB_PASSWORD_CLI';
GRANT ALL PRIVILEGES ON *.* TO '$DB_USERNAME_CLI'@'%' WITH GRANT OPTION;
FLUSH PRIVILEGES;
EOF



# Install vsftpd
apt-get -y install vsftpd
systemctl enable vsftpd

VSFTPD_CONF=/etc/vsftpd.conf
touch $VSFTPD_CONF
cat > "$VSFTPD_CONF" <<EOF
listen=No
listen_port=21
listen_ipv6=Yes
anonymous_enable=NO
local_enable=YES
write_enable=YES
dirmessage_enable=YES
use_localtime=YES
xferlog_enable=YES
connect_from_port_20=YES
ftpd_banner=Welcome to Ultra-Domain FTP.
chroot_local_user=YES
allow_writeable_chroot=YES
secure_chroot_dir=/var/run/vsftpd/empty
pam_service_name=vsftpd
rsa_cert_file=/etc/ssl/certs/ssl-cert-snakeoil.pem
rsa_private_key_file=/etc/ssl/private/ssl-cert-snakeoil.key
ssl_enable=NO
EOF
systemctl restart vsftpd




echo "Last steps..."
echo 'DefaultStartLimitIntervalSec=1s' >> /usr/lib/systemd/system/user@.service
echo 'DefaultStartLimitBurst=50' >> /usr/lib/systemd/system/user@.service
echo 'StartLimitBurst=0' >> /usr/lib/systemd/system/user@.service
systemctl daemon-reload
TASK=/etc/cron.d/www.crontab
touch $TASK
cat > "$TASK" <<EOF
10 3 * * * certbot renew --nginx --non-interactive --post-hook "systemctl reload nginx"
20 3 * * * echo 3 > /proc/sys/vm/drop_caches && swapoff -a && swapon -a
EOF
crontab $TASK
systemctl restart nginx.service

echo "Installation has been completed..."


