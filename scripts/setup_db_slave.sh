#!/bin/bash
bash /vagrant/scripts/common.sh
apt update && apt install -y mysql-server

sed -i 's/bind-address.*/bind-address = 0.0.0.0/' /etc/mysql/mysql.conf.d/mysqld.cnf

cat <<EOF >> /etc/mysql/mysql.conf.d/mysqld.cnf
server-id=2
relay-log=relay-log
EOF

systemctl restart mysql
sleep 5

# Attente du dump et des infos
while [ ! -f /vagrant/master_info.txt ] || [ ! -f /vagrant/tpdb.sql ]; do
  echo "En attente du dump et des infos du master..."
  sleep 5
done

source /vagrant/master_info.txt

# Import initial
mysql -e "DROP DATABASE IF EXISTS tpdb;"
mysql -e "CREATE DATABASE tpdb;"
mysql tpdb < /vagrant/tpdb.sql

# Réplication
mysql <<EOF
STOP SLAVE;
RESET SLAVE ALL;

CHANGE MASTER TO
MASTER_HOST='192.168.56.13',
MASTER_USER='repl',
MASTER_PASSWORD='replpass',
MASTER_LOG_FILE='$MASTER_LOG_FILE',
MASTER_LOG_POS=$MASTER_LOG_POS;

START SLAVE;
EOF

# User applicatif en lecture
mysql <<EOF
CREATE USER IF NOT EXISTS 'tpuser'@'%' IDENTIFIED BY 'tppass';
GRANT SELECT ON tpdb.* TO 'tpuser'@'%';
FLUSH PRIVILEGES;
EOF

mysql -e "SHOW SLAVE STATUS\G" | egrep "Slave_IO_Running|Slave_SQL_Running"

echo "Slave prêt et synchronisé."
