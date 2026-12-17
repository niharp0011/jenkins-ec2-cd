#!/bin/bash

set -e

echo "========================================"
echo " Updating Ubuntu packages"
echo "========================================"
sudo apt update
sudo apt upgrade -y

echo "========================================"
echo " Installing Java 21"
echo "========================================"
sudo apt install -y openjdk-21-jdk

echo "Java Version:"
java -version

echo "========================================"
echo " Installing Docker"
echo "========================================"
sudo apt install -y docker.io

sudo systemctl enable docker
sudo systemctl start docker

echo "Docker Version:"
docker --version

echo "========================================"
echo " Adding ubuntu user to Docker group"
echo "========================================"
if id "ubuntu" &>/dev/null; then
    sudo usermod -aG docker ubuntu
    echo "User 'ubuntu' added to docker group."
else
    echo "User 'ubuntu' not found. Skipping docker group assignment."
fi

echo "========================================"
echo " Installing Jenkins"
echo "========================================"

sudo mkdir -p /etc/apt/keyrings

curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key \
| sudo tee /etc/apt/keyrings/jenkins-keyring.asc >/dev/null

echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
| sudo tee /etc/apt/sources.list.d/jenkins.list >/dev/null

sudo apt update
sudo apt install -y jenkins

sudo systemctl enable jenkins
sudo systemctl start jenkins

echo "========================================"
echo " Jenkins Status"
echo "========================================"
sudo systemctl --no-pager status jenkins

echo "========================================"
echo " Docker Test"
echo "========================================"
docker run hello-world || echo "Please log out and log back in before running Docker without sudo."

echo "========================================"
echo " Jenkins Initial Admin Password"
echo "========================================"
if [ -f /var/lib/jenkins/secrets/initialAdminPassword ]; then
    sudo cat /var/lib/jenkins/secrets/initialAdminPassword
else
    echo "Jenkins password file not found."
fi

echo "========================================"
echo " Installation Completed"
echo "========================================"
echo "Access Jenkins at:"
echo "http://<SERVER_PUBLIC_IP>:8080"
