#!/bin/bash

#!/bin/bash

# ===================================
# INSTALADOR RiaECG - Raspberry Pi
# ===================================

set -e

# ===================================
# CONFIGURACION GENERAL
# ===================================

ETH_IP="192.168.10.17/24"
ETH_CONNECTION="ETH0_STATIC"

DB_NAME="olitester"
DB_TABLE="oliecg"
DB_USER="pi"
DB_PASS="1111"

echo "======================================="
echo " Instalador RiaECG"
echo "======================================="

# ===================================
# ACTUALIZAR SISTEMA
# ===================================

sudo apt update
sudo apt full-upgrade -y

# ===================================
# INSTALAR PAQUETES BASICOS
# ===================================

sudo apt install -y \
    git \
    curl \
    wget \
    nano \
    net-tools \
    network-manager \
    openssh-server \
    mariadb-server

# ===================================
# HABILITAR SSH
# ===================================

sudo systemctl enable ssh
sudo systemctl start ssh

# ===================================
# CONFIGURAR ETHERNET eth0
# ===================================

echo "Configurando Ethernet eth0 con IP fija $ETH_IP..."

sudo nmcli con delete "$ETH_CONNECTION" 2>/dev/null || true

sudo nmcli con add \
    type ethernet \
    ifname eth0 \
    con-name "$ETH_CONNECTION" \
    ipv4.method manual \
    ipv4.addresses "$ETH_IP" \
    autoconnect yes

sudo nmcli con up "$ETH_CONNECTION" || true

# ===================================
# CONFIGURAR MARIADB
# ===================================

echo "Configurando MariaDB..."

sudo systemctl enable mariadb
sudo systemctl start mariadb

sudo sed -i 's/^bind-address.*/bind-address = 0.0.0.0/' /etc/mysql/mariadb.conf.d/50-server.cnf

sudo mariadb << EOF
CREATE DATABASE IF NOT EXISTS $DB_NAME;

CREATE USER IF NOT EXISTS '$DB_USER'@'%' IDENTIFIED BY '$DB_PASS';
CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASS';

GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'%';
GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'localhost';

FLUSH PRIVILEGES;

USE $DB_NAME;

CREATE TABLE IF NOT EXISTS $DB_TABLE (
    stamp VARCHAR(25) NOT NULL,
    data DATETIME NOT NULL,
    codigo VARCHAR(128) NOT NULL,
    nserie INT(11) NOT NULL DEFAULT 0,

    plcok SMALLINT DEFAULT 0,
    rpiwifiok SMALLINT DEFAULT 0,
    rpistart SMALLINT DEFAULT 0,
    rpiresult SMALLINT DEFAULT 0,
    testeresult SMALLINT DEFAULT 0,

    reserva1 SMALLINT DEFAULT 0,
    reserva2 SMALLINT DEFAULT 0,

    tempo1 FLOAT DEFAULT 0,
    tempo2 FLOAT DEFAULT 0,
    tempo3 FLOAT DEFAULT 0,
    tempo4 FLOAT DEFAULT 0,

    PRIMARY KEY (stamp)
);
EOF

sudo systemctl restart mariadb

# ===================================
# MOSTRAR RESULTADO
# ===================================

echo ""
echo "======================================="
echo " Instalacion finalizada correctamente"
echo "======================================="
echo "Ethernet eth0 : $ETH_IP"
echo "Base de datos : $DB_NAME"
echo "Tabla         : $DB_TABLE"
echo "Usuario DB    : $DB_USER"
echo "Password DB   : $DB_PASS"
echo "SSH           : habilitado"
echo "======================================="
echo ""
echo "Verificar IP Ethernet:"
echo "ip addr show eth0"
echo ""
echo "Probar MariaDB:"
echo "mariadb -u $DB_USER -p$DB_PASS $DB_NAME"
echo "======================================="