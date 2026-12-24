define nagios::check::redis_mdbs (
  $ensure = undef,
  $modes  = {},
  Optional[Variant[String, Sensitive[String]]] $pass = undef,
  $fqdn,
  $port,
) {

  # Set options from parameters unless already set inside args
  $arg_db   = "-d ${title} "
  $arg_port = "-p ${port} "
  $arg_domain = "-H ${fqdn} "

  # $pass may be Sensitive, but it is NOT protected here: it ends up in the
  # check_command of an exported nagios_service, so it is still in plain text in
  # the catalog, PuppetDB and the nagios server configuration.
  $pass_plain = $pass ? {
    Sensitive => $pass.unwrap,
    default   => $pass,
  }
  if $pass != undef {
    $arg_pass = "-x ${pass_plain} "
  } else {
    $arg_pass = ''
  }

  $modes.each |$mode, $args_mode| {
    if $args_mode {
      $args = $args_mode
    } else {
      $args = undef
    }
    case $mode {
      'hitrate', 'response_time', 'uptime_in_seconds': {
        $check_param = "-f --${mode}="
      }
      default: {
        $check_param = "--perfvars=${mode} --${mode}="
      }
    }
    $global_args = strip("!${arg_domain}${arg_db}${arg_port}${arg_pass}${check_param}${args}")

    nagios::service { "check_redis_mdbs_${fqdn}_${title}_${mode}":
      check_command       => "check_redis${global_args}",
      service_description => "redis_${title}_${mode}",
      servicegroups       => 'redis',
    }
  }


}
