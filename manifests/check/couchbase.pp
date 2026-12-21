class nagios::check::couchbase (
  $ensure                   = undef,
  $args                     = '',
  $couchbase_data_file_name = '/tmp/couchbase_data_file_name',
  $couchbase_cbstats        = '/opt/couchbase/bin/cbstats',
  $couchbase_host           = '127.0.0.1',
  $couchbase_port           = '11211',
  $couchbase_user           = undef,
  Optional[Variant[String, Sensitive[String]]] $couchbase_pass = undef,
  $couchbase_bucket         = undef,
  $check_title              = $::nagios::client::host_name,
  $servicegroups            = undef,
  $check_period             = $::nagios::client::service_check_period,
  $contact_groups           = $::nagios::client::service_contact_groups,
  $first_notification_delay = $::nagios::client::service_first_notification_delay,
  $max_check_attempts       = $::nagios::client::service_max_check_attempts,
  $notification_period      = $::nagios::client::service_notification_period,
  $use                      = $::nagios::client::service_use,
) inherits ::nagios::client {

  # Credentials and bucket are passed as plugin options from the nrpe
  # snippet (mode 0640) rather than baked into the world-readable plugin.
  # Values are single-quoted since nrpe runs the command through a shell.
  # Options already present inside $args take precedence.
  if $args !~ /(^|\s)-u/ and $couchbase_user != undef {
    $_user = regsubst($couchbase_user, "'", "'\\\\''", 'G')
    $arg_u = "-u '${_user}' "
  } else {
    $arg_u = ''
  }
  if $args !~ /(^|\s)-p/ and $couchbase_pass != undef {
    $pass_sensitive = $couchbase_pass =~ Sensitive
    $pass_plain = $pass_sensitive ? {
      true    => $couchbase_pass.unwrap,
      default => $couchbase_pass,
    }
    $_pass = regsubst($pass_plain, "'", "'\\\\''", 'G')
    $arg_p = "-p '${_pass}' "
  } else {
    $pass_sensitive = false
    $arg_p = ''
  }
  if $args !~ /(^|\s)-b/ and $couchbase_bucket != undef {
    $_bucket = regsubst($couchbase_bucket, "'", "'\\\\''", 'G')
    $arg_b = "-b '${_bucket}' "
  } else {
    $arg_b = ''
  }
  $globalargs_plain = strip("${arg_u}${arg_p}${arg_b}${args}")
  # Keep the args (and so the nrpe snippet) Sensitive when the password is
  $globalargs = $pass_sensitive ? {
    true    => Sensitive($globalargs_plain),
    default => $globalargs_plain,
  }

  nagios::client::nrpe_plugin { 'check_couchbase':
    ensure => $ensure,
    # The non-secret $couchbase_* parameters are used inside the template
    erb    => true,
  }

  nagios::client::nrpe_file { 'check_couchbase':
    ensure => $ensure,
    args   => $globalargs,
  }

  nagios::service { "check_couchbase_${check_title}":
    ensure                   => $ensure,
    check_command            => 'check_nrpe_couchbase',
    service_description      => 'couchbase',
    servicegroups            => $servicegroups,
    check_period             => $check_period,
    contact_groups           => $contact_groups,
    first_notification_delay => $first_notification_delay,
    notification_period      => $notification_period,
    max_check_attempts       => $max_check_attempts,
    use                      => $use,
  }

}
