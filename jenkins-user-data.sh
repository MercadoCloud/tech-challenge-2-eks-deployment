#!/bin/bash
set -eux
apt-get update
apt-get install -y fontconfig openjdk-21-jre docker.io curl wget gnupg unzip

# Add swap to help Jenkins run on a small instance
fallocate -l 2G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab

# Install Jenkins
mkdir -p /usr/share/keyrings
wget -O /usr/share/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key
echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" > /etc/apt/sources.list.d/jenkins.list
apt-get update
apt-get install -y jenkins

usermod -aG docker jenkins
systemctl enable docker
systemctl enable jenkins
systemctl start docker
systemctl start jenkins
