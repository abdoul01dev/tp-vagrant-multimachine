#!/bin/bash
apt update -y
apt install -y nginx

cat <<EOF > /etc/nginx/sites-available/default
upstream backend {
    server 192.168.56.11;
    server 192.168.56.12;
}

server {
    listen 80;
    location / {
        proxy_pass http://backend;
    }
}
EOF

systemctl restart nginx
