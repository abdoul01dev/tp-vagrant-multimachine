#!/bin/bash
set -e

echo "=== Mise à jour du système ==="
apt update -y
apt install -y apt-transport-https software-properties-common wget curl

echo "=== Installation de Prometheus ==="
apt install -y prometheus

echo "=== Ajout du dépôt officiel Grafana ==="
wget -q -O - https://packages.grafana.com/gpg.key | apt-key add -
add-apt-repository "deb https://packages.grafana.com/oss/deb stable main"

apt update -y
apt install -y grafana

echo "=== Activation des services ==="
systemctl daemon-reexec
systemctl daemon-reload

systemctl enable prometheus
systemctl start prometheus

systemctl enable grafana-server
systemctl start grafana-server

echo "=== Vérification des services ==="
systemctl status prometheus --no-pager
systemctl status grafana-server --no-pager
