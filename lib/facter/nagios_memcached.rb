# Create custom nagios_memcached if memcached is found

if File.exist?('/usr/bin/memcached')
  Facter.add('nagios_memcached') { setcode { true } }
end

