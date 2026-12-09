#!/bin/bash
set -euxo pipefail
exec > >(tee -a /var/log/nagios-bootstrap.log) 2>&1
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y nagios4 nagios4-cgi nagios-nrpe-plugin monitoring-plugins apache2
a2enmod cgi
a2enconf nagios4-cgi || true
cat > /etc/nagios4/conf.d/target1.cfg <<'EOF'
define host {
    use                     generic-host
    host_name               target1
    alias                   Terraform Nagios Target 01
    address                 ${target_private_ip}
    check_command           check-host-alive
    max_check_attempts      3
    check_interval          1
    retry_interval          1
}

define service {
    use                     generic-service
    host_name               target1
    service_description     PING
    check_command           check_ping!100.0,20%!500.0,60%
}

define service {
    use                     generic-service
    host_name               target1
    service_description     HTTP
    check_command           check_http
}

define service {
    use                     generic-service
    host_name               target1
    service_description     NRPE Load
    check_command           check_nrpe!check_load
}

define service {
    use                     generic-service
    host_name               target1
    service_description     NRPE Disk
    check_command           check_nrpe!check_disk
}
EOF
nagios4 -v /etc/nagios4/nagios.cfg
systemctl enable --now nagios4
systemctl enable --now apache2
systemctl restart nagios4
systemctl restart apache2
