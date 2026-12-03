#!/bin/bash

set -e

# Update Ubuntu
apt-get update -y

# Install required packages
apt-get install -y \
    nginx \
    python3 \
    python3-pip \
    python3-venv \
    curl \
    docker.io

# Enable Docker
systemctl enable docker
systemctl start docker

# Allow ubuntu to use Docker
usermod -aG docker ubuntu

# Configure Nginx as reverse proxy
cat > /etc/nginx/sites-available/default <<'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    server_name _;

    location / {

        proxy_pass http://127.0.0.1:8000;

        proxy_http_version 1.1;

        proxy_set_header Host $host;

        proxy_set_header X-Real-IP $remote_addr;

        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;

        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

# Validate Nginx
nginx -t

# Enable Nginx
systemctl enable nginx

systemctl restart nginx

# Verification
python3 --version

docker --version

nginx -v

echo "Ubuntu + Python + Docker + Nginx installation completed"
