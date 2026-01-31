#!/bin/bash
set -e

echo "=== Initialisation commune ==="

# Mise à jour du système
apt update -y
apt upgrade -y

# Outils de base utiles partout
apt install -y \
  curl \
  wget \
  net-tools \
  vim \
  git \
  ca-certificates \
  apt-transport-https \
  software-properties-common

# Désactivation du firewall Ubuntu (pour éviter les blocages en TP)
ufw disable || true

echo "=== Common setup terminé ==="
