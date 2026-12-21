class nagios::plugin::zookeeper {

  # Multiple checks need this file
  file { "${nagios::client::plugin_dir}/check_zookeeper":
    owner   => 'root',
    group   => 'root',
    mode    => '0755',
    content => template("${module_name}/plugins/check_zookeeper"),
  }

}


