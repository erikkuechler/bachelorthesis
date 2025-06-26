class web {
  package { ['apache2', 'php', 'php-mysql', 'libapache2-mod-php']:
    ensure => installed,
    notify => Service['apache2'],
  }
  file { '/var/www/html/index.php':
    ensure  => file,
    content => epp('web/index.php.epp', {
      'db_host'     => lookup('db_host'),
      'db_name'     => lookup('db_name'),
      'db_user'     => lookup('db_user'),
      'db_password' => lookup('db_password'),
    }),
    owner   => 'www-data',
    group   => 'www-data',
    mode    => '0644',
  }
  file { '/var/www/html/index.html': ensure => absent }
  service { 'apache2': ensure => running, enable => true }
}
