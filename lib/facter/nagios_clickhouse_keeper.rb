# Create custom nagios_clickhouse_keeper facts

keeper_coordination_dir = '/var/lib/clickhouse/coordination'
cluster_name_file  = '/var/lib/clickhouse/keeper_cluster_name'

if File.exists?(keeper_coordination_dir)
  Facter.add('nagios_clickhouse_keeper') { setcode { true } }
end

if File.exists?(cluster_name_file)
  cluster_name = File.read(cluster_name_file)
  Facter.add('nagios_clickhouse_keeper_cluster_name') { setcode { cluster_name } }
end
