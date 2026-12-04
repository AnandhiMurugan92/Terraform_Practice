#!/bin/bash
set -e

apt-get update -y

apt-get install -y \
  docker.io \
  curl

systemctl enable docker
systemctl start docker

usermod -aG docker ubuntu

# Required kernel setting for SonarQube/Elasticsearch
sysctl -w vm.max_map_count=524288

echo 'vm.max_map_count=524288' >> /etc/sysctl.conf

docker volume create sonarqube_data
docker volume create sonarqube_logs
docker volume create sonarqube_extensions

docker run -d \
  --name sonarqube \
  --restart unless-stopped \
  -p 9000:9000 \
  -v sonarqube_data:/opt/sonarqube/data \
  -v sonarqube_logs:/opt/sonarqube/logs \
  -v sonarqube_extensions:/opt/sonarqube/extensions \
  sonarqube:lts-community