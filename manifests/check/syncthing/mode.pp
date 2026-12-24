# Definition only meant to be called from check::syncthing, once for each mode
#
define nagios::check::syncthing::mode (
  $ensure                   = $::nagios::check::syncthing::ensure,
  $globalargs               = $::nagios::check::syncthing::globalargs,
  $modes_enabled            = $::nagios::check::syncthing::modes_enabled,
  $modes_disabled           = $::nagios::check::syncthing::modes_disabled,
  # service
  $check_title              = $::nagios::client::host_name,
  $servicegroups            = 'syncthing',
  $check_period             = $::nagios::client::service_check_period,
  $contact_groups           = $::nagios::client::service_contact_groups,
  $first_notification_delay = $::nagios::client::service_first_notification_delay,
  $max_check_attempts       = $::nagios::client::service_max_check_attempts,
  $notification_period      = $::nagios::client::service_notification_period,
  $use                      = $::nagios::client::service_use,
) {

  $mode = $title
  # Get the args passed to the main class for our mode
  $args_mode = getvar("nagios::check::syncthing::args_${title}")


  if $ensure == 'absent' or
  ( $modes_disabled != [] and $mode in $modes_disabled ) or
  ( $modes_enabled != [] and ! ( $mode in $modes_enabled ) ) {

    $ensure_mode = 'absent'
    $fullargs = undef

  } else {
    $ensure_mode = $ensure
    # Get the args passed to the main class for our mode
    # Keep the full args (and so the nrpe snippet) Sensitive when $globalargs is
    $fullargs = $globalargs ? {
      Sensitive => Sensitive(strip("${globalargs.unwrap} --action check_${mode} ${args_mode}")),
      default   => strip("${globalargs} --action check_${mode} ${args_mode}"),
    }

  }

  nagios::client::nrpe_file { "check_syncthing_${mode}":
    ensure => $ensure_mode,
    plugin => 'check_syncthing',
    args   => $fullargs,
  }

  nagios::service { "check_syncthing_${mode}_${check_title}":
    ensure                   => $ensure_mode,
    check_command            => "check_nrpe_syncthing_${mode}",
    service_description      => "syncthing_${mode}",
    servicegroups            => $servicegroups,
    check_period             => $check_period,
    contact_groups           => $contact_groups,
    first_notification_delay => $first_notification_delay,
    notification_period      => $notification_period,
    max_check_attempts       => $max_check_attempts,
    use                      => $use,
  }

}
