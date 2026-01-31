#!/bin/bash
bash /vagrant/scripts/common.sh

apt install -y apache2 php php-mysql

# Supprimer la page par défaut
rm -f /var/www/html/index.html

# Récupérer l'IP du réseau privé 192.168.56.x
IP=$(hostname -I | tr ' ' '\n' | grep '^192\.168\.56\.')

cat <<EOF > /var/www/html/index.php
<?php
ini_set('display_errors', 1);
error_reporting(E_ALL);

\$host = "192.168.56.13";
\$user = "tpuser";
\$pass = "tppass";
\$db   = "tpdb";

\$conn = new mysqli(\$host, \$user, \$pass, \$db);

if (\$conn->connect_error) {
    die("Erreur DB : " . \$conn->connect_error);
}

if (isset(\$_POST['msg'])) {
    \$msg = \$conn->real_escape_string(\$_POST['msg']);
    \$conn->query("INSERT INTO messages(contenu) VALUES ('\$msg')");
}

\$result = \$conn->query("SELECT * FROM messages");
?>
<!DOCTYPE html>
<html>
<head>
  <title>TP Load Balancer</title>
</head>
<body>
  <h1>Application Web TP Vagrant</h1>
  <p>Réponse servie par le serveur : <b><?php echo "$IP"; ?></b></p>

  <form method="POST">
    <input type="text" name="msg" placeholder="Votre message">
    <input type="submit" value="Envoyer">
  </form>

  <h2>Messages stockés :</h2>
  <ul>
    <?php while(\$row = \$result->fetch_assoc()): ?>
      <li><?php echo htmlspecialchars(\$row['contenu']); ?></li>
    <?php endwhile; ?>
  </ul>

</body>
</html>
EOF

systemctl restart apache2
