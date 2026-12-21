# Create custom nagios_trafficserver fact if the traffic_server binary is found

if File.exist?('/usr/bin/traffic_server')
  Facter.add('nagios_trafficserver') { setcode { true } }
end
