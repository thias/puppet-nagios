class nagios::check::syncthing (
  $ensure                   = undef,
  $package                  = getvar('::nagios::params::python_request'),
  # common args for all modes 'as-is' for the check script
  $args                     = '',
  # common args for all modes as individual parameters
  Optional[Variant[String, Sensitive[String]]] $api_key = undef,
  # modes selectively enabled and/or disabled
  $modes_enabled            = [],
  $modes_disabled           = [],
  $args_alive               = '',
  $args_devices             = '',
  $args_folder_status       = '',
  $args_last_scans          = '',

) {

  #if versioncmp($facts['os']['release']['major'], '8') >= 0 {
  #  $package = 'python3-requests'
  #} else {
  #  $package = 'python2-requests'
  #}

  nagios::client::nrpe_plugin { 'check_syncthing':
    ensure  => $ensure,
    package => $package,
  }

  # Set options from parameters unless already set inside args
  # $api_key may be Sensitive, but the check command line needs the plain value
  $api_key_plain = $api_key ? {
    Sensitive => $api_key.unwrap,
    default   => $api_key,
  }
  if $args !~ /-X/ and $api_key != undef {
    $arg_x = "-X ${api_key_plain} "
  } else {
    $arg_x = ''
  }

  $globalargs_plain = strip("-H localhost ${arg_x}${args}")
  # Keep the args (and so the nrpe snippet) Sensitive when $api_key is
  $globalargs = $api_key ? {
    Sensitive => Sensitive($globalargs_plain),
    default   => $globalargs_plain,
  }

  $modes = [
    'alive',
    'devices',
    'folders_status',
    'last_scans',
  ]
  nagios::check::syncthing::mode { $modes:
  }

}
