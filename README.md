# TP Vagrant – Infrastructure Multi-machines avec Load Balancer, Web, MySQL Replication & Monitoring

Projet académique / professionnel visant à mettre en place une **infrastructure complète et hautement disponible** simulée avec **Vagrant** et des scripts d'approvisionnement **Bash**.

L'architecture comprend :
- Un **Load Balancer** (NGINX ou HAProxy)
- Deux **serveurs Web** (Apache + PHP)
- Une base de données **MySQL** en **maître-esclave** (réplication asynchrone)
- Une machine de **monitoring** (Prometheus + Grafana)
- Une machine **client** pour les tests

L'ensemble est **100% automatisé** et reproductible.

## Architecture globale


                +-----------------+
                |     Client      |
                |  192.168.56.16  |
                +--------+--------+
                         |
                         v
                +-----------------+
                |  Load Balancer  |
                |  192.168.56.10  |
                +--------+--------+
                         |
           +-------------+-------------+
           |                           |
    +------+------+             +------+------+
    |   Web 1     |             |   Web 2     |
    |192.168.56.11|             |192.168.56.12|
    +-------------+             +-------------+
           |                           |
           +-------------+-------------+
                         |
                         v
                +-----------------+
                |   DB Master     |
                |  192.168.56.13  |
                +--------+--------+
                         |
                         v
                +-----------------+
                |    DB Slave     |
                |  192.168.56.14  |
                +-----------------+   

                                        +-----------------+
                                        |    DB Slave     |
                                        |  192.168.56.14  |
                                        +-----------------+  

                Monitoring : 192.168.56.15 (Prometheus + Grafana)