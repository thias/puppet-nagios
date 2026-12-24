# Define:
#
# Only meant to be called from check::clickhouse_keeper, and looking up
# many variables directly there.
#

define nagios::check::clickhouse_keeper::key () {

  $key = $title

  # Get the variables we need
  $check_title   = $::nagios::client::host_name
  $globalargs    = $::nagios::check::clickhouse_keeper::globalargs
  $keys_enabled  = $::nagios::check::clickhouse_keeper::keys_enabled
  $keys_disabled = $::nagios::check::clickhouse_keeper::keys_disabled
  $ensure        = $::nagios::check::clickhouse_keeper::ensure
  $plugin        = $::nagios::check::clickhouse_keeper::plugin

  # Get the args passed to the main class for our key
  $args_key = getvar("nagios::check::clickhouse_keeper::args_${key}")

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
      servicegroups       => 'clickhouse_keeper',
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

