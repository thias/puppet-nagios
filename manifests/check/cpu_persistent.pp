class nagios::check::cpu_persistent (
  Enum['present', 'absent'] $ensure                   = 'absent',
  # Average CPU usage, in percent
  Integer[1,100]            $warn                     = 90,
  Integer[1,100]            $crit                     = 95,
  # Period to average, in minutes. Must be longer than the check interval
  Integer[1]                $warn_duration            = 10,
  Integer[1]                $crit_duration            = 15,
  # Additional arguments
  String                    $args                     = '',
  Optional[String]          $check_title              = $::nagios::client::host_name,
  Optional[String]          $servicegroups            = undef,
  Optional[String]          $check_period             = $::nagios::client::service_check_period,
  Optional[String]          $contact_groups           = $::nagios::client::service_contact_groups,
  Optional[String]          $first_notification_delay = $::nagios::client::service_first_notification_delay,
  Optional[String]          $max_check_attempts       = $::nagios::client::service_max_check_attempts,
  Optional[String]          $notification_period      = $::nagios::client::service_notification_period,
  Optional[String]          $use                      = $::nagios::client::service_use,
) inherits ::nagios::client {

  if $warn > $crit {
    fail('nagios::check::cpu_persistent: warn must not be greater than crit')
  }

  nagios::client::nrpe_plugin { 'check_cpu_persistent':
    ensure => $ensure,
  }

  nagios::client::nrpe_file { 'check_cpu_persistent':
    ensure => $ensure,
    args   => strip("-w ${warn} -c ${crit} --warn-duration ${warn_duration} --crit-duration ${crit_duration} ${args}"),
  }

  nagios::service { "check_cpu_persistent_${check_title}":
    ensure                   => $ensure,
    check_command            => 'check_nrpe_cpu_persistent',
    service_description      => 'cpu_persistent',
    servicegroups            => $servicegroups,
    check_period             => $check_period,
    contact_groups           => $contact_groups,
    first_notification_delay => $first_notification_delay,
    notification_period      => $notification_period,
    max_check_attempts       => $max_check_attempts,
    use                      => $use,
  }

}
