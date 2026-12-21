# Define: nagios::client::nrpe_file
#
# Install check-specific client nrpe configuration snippet files.
#
define nagios::client::nrpe_file (
  $ensure    = undef,
  $plugin    = $name,
  $template  = 'check_generic',
  $command   = $name,
  $sudo      = false,
  $sudo_user = undef,
  $args      = false,
) {

  # $args may be Sensitive: the template gets the unwrapped value, and the
  # rendered content is then wrapped as Sensitive so it is redacted from
  # diffs, logs and reports. Plain $args keep plain (diffable) content.
  if $args =~ Sensitive {
    $_args    = $args.unwrap
    $_content = Sensitive(template("nagios/nrpe-${template}.cfg.erb"))
  } else {
    $_args    = $args
    $_content = template("nagios/nrpe-${template}.cfg.erb")
  }

  file { "${nagios::params::nrpe_cfg_dir}/nrpe-${title}.cfg":
    ensure  => $ensure,
    owner   => 'root',
    group   => $nagios::client::nrpe_group,
    mode    => '0640',
    content => $_content,
    notify  => Service[$nagios::params::nrpe_service],
  }

}
