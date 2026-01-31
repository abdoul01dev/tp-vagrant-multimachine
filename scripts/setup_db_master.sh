#!/bin/bash
bash /vagrant/scripts/common.sh
apt update && apt install -y mysql-server

sed -i 's/bind-address.*/bind-address = 0.0.0.0/' /etc/mysql/mysql.conf.d/mysqld.cnf

cat <<EOF >> /etc/mysql/mysql.conf.d/mysqld.cnf
server-id=1
log_bin=mysql-bin
EOF

systemctl restart mysql
sleep 5

# Base et table
mysql <<EOF
CREATE DATABASE IF NOT EXISTS tpdb;
USE tpdb;
CREATE TABLE IF NOT EXISTS messages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  contenu TEXT
);
EOF

# Utilisateurs
mysql <<EOF
CREATE USER IF NOT EXISTS 'tpuser'@'%' IDENTIFIED BY 'tppass';
GRANT ALL PRIVILEGES ON tpdb.* TO 'tpuser'@'%';

DROP USER IF EXISTS 'repl'@'%';
CREATE USER 'repl'@'%' IDENTIFIED WITH mysql_native_password BY 'replpass';
GRANT REPLICATION SLAVE ON *.* TO 'repl'@'%';
FLUSH PRIVILEGES;
EOF

# Verrouillage + dump + infos réplication
mysql -e "FLUSH TABLES WITH READ LOCK;"

MASTER_STATUS=$(mysql -e "SHOW MASTER STATUS\G")
FILE=$(echo "$MASTER_STATUS" | grep File | awk '{print $2}')
POS=$(echo "$MASTER_STATUS" | grep Position | awk '{print $2}')

mysqldump tpdb > /vagrant/tpdb.sql

echo "MASTER_LOG_FILE=$FILE" > /vagrant/master_info.txt
echo "MASTER_LOG_POS=$POS" >> /vagrant/master_info.txt

mysql -e "UNLOCK TABLES;"

echo "Master prêt + dump tpdb généré."
