class nagios::check::postfix_queue (
  Enum['present','absent'] $ensure                   = 'present',
  Optional[Integer]        $warning_threshold        = 20,
  Optional[Integer]        $critical_threshold       = 50,
  Boolean                  $deferred_only            = false,
  Optional[String]         $check_title              = $::nagios::client::host_name,
  Optional[String]         $servicegroups            = undef,
  Optional[String]         $check_period             = $::nagios::client::service_check_period,
  Optional[String]         $contact_groups           = $::nagios::client::service_contact_groups,
  Optional[String]         $first_notification_delay = $::nagios::client::service_first_notification_delay,
  Optional[String]         $max_check_attempts       = $::nagios::client::service_max_check_attempts,
  Optional[String]         $notification_period      = $::nagios::client::service_notification_period,
  Optional[String]         $use                      = $::nagios::client::service_use,
) inherits ::nagios::client {

  if $ensure != 'absent' {
    # Deploy the plugin script
    file { '/usr/lib64/nagios/plugins/check_postfix_queue_v2.sh':
      ensure => file,
      owner  => 'root',
      group  => 'root',
      mode   => '0755',
      source => "puppet:///modules/${module_name}/scripts/check_postfix_queue_v2.sh",
    }
  }

  # Compose argument string
  $arg_w = "-w ${warning_threshold}"
  $arg_c = "-c ${critical_threshold}"
  $arg_d = $deferred_only ? { true => '--deferred', false => '' }
  $fullargs = strip("${arg_w} ${arg_c} ${arg_d}")

  # Register NRPE command
  nagios::client::nrpe_file { 'check_postfix_queue':
    ensure  => $ensure,
    args    => $fullargs,
    require => File['/usr/lib64/nagios/plugins/check_postfix_queue_v2.sh'],
    plugin  => 'check_postfix_queue_v2.sh',
  }

  # Register or export the Nagios service
  nagios::service { "check_postfix_queue_${check_title}":
    ensure                   => $ensure,
    check_command            => 'check_nrpe_postfix_queue',
    service_description      => 'postfix_mail_queue',
    servicegroups            => $servicegroups,
    check_period             => $check_period,
    contact_groups           => $contact_groups,
    first_notification_delay => $first_notification_delay,
    notification_period      => $notification_period,
    max_check_attempts       => $max_check_attempts,
    use                      => $use,
  }
}

