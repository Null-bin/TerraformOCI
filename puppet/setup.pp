# Puppet script para configuração pós-provisionamento
class oci_autoscale::setup {
  package { 'nginx':
    ensure => installed,
  }

  service { 'nginx':
    ensure => running,
    enable => true,
  }
}
