# Create custom nagios_squid fact

binaries = [
  '/usr/sbin/squid',
]

binaries.each do |filename|
  if File.exist?(filename)
    Facter.add('nagios_squid') { setcode { true } }
  end
end
