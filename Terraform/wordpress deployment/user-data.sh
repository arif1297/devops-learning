#!/bin/bash
set -e

dnf update -y
dnf install nginx -y

systemctl start nginx
systemctl enable nginx

dnf install php php-common php-fpm -y
dnf install php-mysqlnd -y
systemctl start php-fpm
systemctl enable php-fpm

dnf install mariadb105 mariadb105-server -y
systemctl start mariadb
systemctl enable mariadb

mariadb -e "CREATE DATABASE wordpress;"
mariadb -e "CREATE USER 'db_user'@'localhost' IDENTIFIED BY 'db_pw';"
mariadb -e "GRANT ALL PRIVILEGES ON wordpress.* TO 'db_user'@'localhost';"

wget https://wordpress.org/latest.tar.gz
tar -xzvf latest.tar.gz
mv wordpress/* /usr/share/nginx/html/
cd /usr/share/nginx/html/
cp wp-config-sample.php wp-config.php

sed -i 's/database_name_here/wordpress/' wp-config.php
sed -i 's/username_here/db_user/' wp-config.php
sed -i 's/password_here/db_pw/' wp-config.php

chmod 640 wp-config.php
chown root:apache wp-config.php

cat > /etc/nginx/conf.d/default.conf <<'EOF'
server {
    listen 80;
    server_name _;

    root /usr/share/nginx/html;
    index index.php index.html;

    location / {
        try_files $uri $uri/ /index.php?$args;
    }

    location ~ \.php$ {
        try_files $uri =404;
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        fastcgi_pass unix:/run/php-fpm/www.sock;
    }
}
EOF

nginx -t &&
systemctl restart nginx
