class lb {
  package { 'haproxy': ensure => installed }
  file { '/etc/haproxy/haproxy.cfg':
    ensure  => file,
    content => epp('lb/haproxy.cfg.epp'),
    notify  => Service['haproxy'],
  }
  service { 'haproxy': ensure => running, enable => true }
}
