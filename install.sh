#!/bin/bash

echo "Actualizando Raspberry Pi..."
sudo apt update
sudo apt full-upgrade -y

echo "Instalando MariaDB..."
sudo apt install mariadb-server -y

echo "Habilitando MariaDB..."
sudo systemctl enable mariadb
sudo systemctl start mariadb

echo "Configurando MariaDB para aceptar conexiones externas..."
sudo sed -i "s/^bind-address.*/bind-address = 0.0.0.0/" /etc/mysql/mariadb.conf.d/50-server.cnf

echo "Creando base de datos olitester..."
sudo mariadb < database.sql

echo "Reiniciando MariaDB..."
sudo systemctl restart mariadb

echo "Instalando herramientas básicas..."
sudo apt install git curl nano net-tools -y

echo "Instalación finalizada correctamente."
echo "Base de datos: olitester"
echo "Tabla: oliecg"
echo "Usuario: pi"
echo "Password: 1111"