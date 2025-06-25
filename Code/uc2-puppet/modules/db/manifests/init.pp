class db {
  package { 'mariadb-server': ensure => installed }
  exec { 'init-db':
    command => "/usr/bin/mysql -e \"
      CREATE DATABASE IF NOT EXISTS ${lookup('db_name')};
      USE ${lookup('db_name')};
      CREATE TABLE IF NOT EXISTS eintraege (
        id INT AUTO_INCREMENT PRIMARY KEY,
        text VARCHAR(255) NOT NULL
      );
      CREATE USER IF NOT EXISTS '${lookup('db_user')}'@'%' IDENTIFIED BY '${lookup('db_password')}';
      GRANT ALL PRIVILEGES ON ${lookup('db_name')}.* TO '${lookup('db_user')}'@'%';
      FLUSH PRIVILEGES;\"",
    path    => ['/usr/bin', '/bin'],
    unless  => "/usr/bin/mysql -e 'SHOW DATABASES;' | grep ${lookup('db_name')}",
    require => Package['mariadb-server'],
  }
  file_line { 'allow-remote-mysql':
    path  => '/etc/mysql/mariadb.conf.d/50-server.cnf',
    line  => 'bind-address = 0.0.0.0',
    match => '^bind-address\s*=.*',
    notify => Service['mariadb'],
  }
}
