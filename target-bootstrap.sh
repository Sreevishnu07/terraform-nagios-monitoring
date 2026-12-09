#!/bin/bash
set -euxo pipefail
exec > >(tee -a /var/log/target-bootstrap.log) 2>&1
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y apache2 nagios-nrpe-server monitoring-plugins
systemctl enable --now nagios-nrpe-server
systemctl enable --now apache2
sed -i 's/^allowed_hosts=.*/allowed_hosts=127.0.0.1,${nagios_private_ip}/' /etc/nagios/nrpe.cfg
sed -i 's/^dont_blame_nrpe=.*/dont_blame_nrpe=0/' /etc/nagios/nrpe.cfg
systemctl restart nagios-nrpe-server
cat > /var/www/html/index.html <<'EOF'
<html>
  <body>
    <h1>Target server is operational</h1>
  </body>
</html>
EOF
systemctl restart apache2