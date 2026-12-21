# Class to enable Apache Traffic Server monitoring (using check_http)
#
# Checks the stats_over_http plugin endpoint, which needs to be enabled
# in plugin.config (and reachable from localhost by default).
#
class nagios::check::trafficserver (
  Optional[Enum['present','absent']] $ensure          = undef,
  String                             $args            = '',
  String                             $host            = 'localhost',
  Integer[1,65535]                   $port            = 8080,
  String                             $uri             = '/_stats',
  # Passed through to nagios::check::http (and nagios::service) as-is
  $servicegroups            = undef,
  $check_period             = undef,
  $contact_groups           = undef,
  $first_notification_delay = undef,
  $max_check_attempts       = undef,
  $notification_period      = undef,
  $use                      = undef,
) {

  # Set options from parameters unless already set inside args
  $arg_h = $args ? {
    /(^|\s)(-H|--hostname)/ => '',
    default                 => "-H ${host} ",
  }
  $arg_p = $args ? {
    /(^|\s)(-p|--port)/ => '',
    default             => "-p ${port} ",
  }
  $arg_u = $args ? {
    /(^|\s)(-u|--url)/ => '',
    default            => "-u '${uri}' ",
  }
  $globalargs = strip("${arg_h}${arg_p}${arg_u}${args}")

  # Unset (undef) parameters fall back to the nagios::check::http defaults
  nagios::check::http { 'trafficserver':
    ensure                   => $ensure,
    args                     => $globalargs,
    servicegroups            => $servicegroups,
    check_period             => $check_period,
    contact_groups           => $contact_groups,
    first_notification_delay => $first_notification_delay,
    max_check_attempts       => $max_check_attempts,
    notification_period      => $notification_period,
    use                      => $use,
  }

}
