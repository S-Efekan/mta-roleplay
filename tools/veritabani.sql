-- MariaDB'de bir kez, yönetici (root) olarak çalıştır. Şifreyi iki satırda da değiştir.
CREATE DATABASE IF NOT EXISTS vrp CHARACTER SET utf8mb4;
CREATE USER IF NOT EXISTS 'vrp'@'localhost' IDENTIFIED BY 'BURAYI_DEGISTIR';
CREATE USER IF NOT EXISTS 'vrp'@'127.0.0.1' IDENTIFIED BY 'BURAYI_DEGISTIR';
GRANT ALL PRIVILEGES ON vrp.* TO 'vrp'@'localhost';
GRANT ALL PRIVILEGES ON vrp.* TO 'vrp'@'127.0.0.1';
