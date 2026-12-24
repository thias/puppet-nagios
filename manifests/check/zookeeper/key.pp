# Define:
#
# Only meant to be called from check::zookeeper, and looking up
# many variables directly there.
#

define nagios::check::zookeeper::key () {

  $key = $title

  # Get the variables we need
  $check_title   = $::nagios::client::host_name
  $globalargs    = $::nagios::check::zookeeper::globalargs
  $keys_enabled  = $::nagios::check::zookeeper::keys_enabled
  $keys_disabled = $::nagios::check::zookeeper::keys_disabled
  $ensure        = $::nagios::check::zookeeper::ensure
  $plugin        = $::nagios::check::zookeeper::plugin

  # Get the args passed to the main class for our key
  $args_key = getvar("nagios::check::zookeeper::args_${key}")

  if ( ( $keys_enabled == [] and $keys_disabled == [] ) or
    ( $keys_enabled != [] and $key in $keys_enabled ) or
    ( $keys_disabled != [] and ! ( $key in $keys_disabled ) ) )
  {
    nagios::client::nrpe_file { "check_${key}":
      ensure => $ensure,
      plugin => $plugin,
      args   => "${globalargs} --output=nagios --key=${title} ${args_key}",
    }
    nagios::service { "check_${key}_${check_title}":
      ensure              => $ensure,
      check_command       => "check_nrpe_${key}",
      service_description => "${key}",
      servicegroups       => 'zookeeper',
    }
  } else {
    nagios::client::nrpe_file { "check_${key}":
      ensure => 'absent',
    }
    nagios::service { "check_${key}_${check_title}":
      ensure        => 'absent',
      check_command => 'foo',
    }
  }

}

