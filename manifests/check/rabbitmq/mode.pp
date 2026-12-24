# Definition only meant to be called from check::rabbitmq, once for each mode
#
define nagios::check::rabbitmq::mode (
  $ensure,
  $globalargs,
  $modes_enabled,
  $modes_disabled,
  # service
  $check_title,
  $servicegroups,
  $check_period,
  $contact_groups,
  $first_notification_delay,
  $max_check_attempts,
  $notification_period,
  $use,
) {

  $mode = $title

  if $ensure == 'absent' or
  ( $modes_disabled != [] and $mode in $modes_disabled ) or
  ( $modes_enabled != [] and ! ( $mode in $modes_enabled ) ) {

    $ensure_mode = 'absent'
    $fullargs = undef

  } else {

    $ensure_mode = $ensure
    # Get the args passed to the main class for our mode
    $args_mode = getvar("::nagios::check::rabbitmq::args_${mode}")
    # Keep the full args (and so the nrpe snippet) Sensitive when $globalargs is
    $fullargs = $globalargs ? {
      Sensitive => Sensitive(strip("${globalargs.unwrap} -a ${title} ${args_mode}")),
      default   => strip("${globalargs} -a ${title} ${args_mode}"),
    }

  }

  nagios::client::nrpe_file { "check_rabbitmq_${mode}":
    ensure => $ensure_mode,
    plugin => 'check_rabbitmq',
    args   => $fullargs,
  }

  nagios::service { "check_rabbitmq_${mode}_${check_title}":
    ensure                   => $ensure_mode,
    check_command            => "check_nrpe_rabbitmq_${mode}",
    service_description      => "rabbitmq_${mode}",
    servicegroups            => $servicegroups,
    check_period             => $check_period,
    contact_groups           => $contact_groups,
    first_notification_delay => $first_notification_delay,
    notification_period      => $notification_period,
    max_check_attempts       => $max_check_attempts,
    use                      => $use,
  }

}
