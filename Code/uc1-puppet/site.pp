node 'agent1' {
  package { 'apache2':
    ensure => installed,
  }
  file { '/var/www/html/index.html':
    ensure  => file,
    content => "<h1>Hallo Welt</h1>\n",
    owner   => 'www-data',
    group   => 'www-data',
    mode    => '0644',
  }
}
