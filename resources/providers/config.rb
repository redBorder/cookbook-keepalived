
# Cookbook:: keepalived
#
# Provider:: config
#

include Keepalived::Helper

action :add do
  begin
    user = new_resource.user
    vrrp_secrets = new_resource.vrrp_secrets
    virtual_ips = new_resource.virtual_ips
    virtual_ips_per_ip = new_resource.virtual_ips_per_ip
    managers = new_resource.managers
    balanced_services = new_resource.balanced_services
    has_any_virtual_ip = new_resource.has_any_virtual_ip
    manager_services = new_resource.manager_services
    ipmgt = new_resource.ipmgt
    iface = new_resource.iface_management
    ipaddress_sync = new_resource.ipaddress_sync
    managers_per_service = new_resource.managers_per_service
    unicast_config = new_resource.unicast_config

    dnf_package 'keepalived' do
      action :upgrade
    end

    # The keepalived notify scripts (notify.erb) use conntrack to drop the UDP
    # entries of a VIP when its iptables REDIRECT rule changes
    dnf_package 'conntrack-tools' do
      action :install
    end

    execute 'create_user' do
      command "/usr/sbin/useradd -r #{user} -s /sbin/nologin"
      ignore_failure true
      not_if "getent passwd #{user}"
    end

    template '/etc/sysconfig/keepalived' do
      cookbook 'keepalived'
      source 'keepalived.erb'
      owner 'root'
      group 'root'
      mode '0644'
      retries 2
      notifies :reload, 'service[keepalived]', :delayed
    end

    unless virtual_ips['external']['nginx']['ip'].nil?
      template '/usr/lib/redborder/bin/rb_keepalived_master_notify_nginx.sh' do
        cookbook 'keepalived'
        source 'notify.erb'
        owner 'root'
        group 'root'
        mode '0755'
        retries 2
        variables(vip: virtual_ips['external']['nginx']['ip'])
        notifies :run, 'execute[apply_keepalived_notify_nginx]', :delayed
      end

      template '/usr/lib/redborder/bin/rb_keepalived_backup_notify_nginx.sh' do
        cookbook 'keepalived'
        source 'notify.erb'
        owner 'root'
        group 'root'
        mode '0755'
        retries 2
        variables(vip: virtual_ips['external']['nginx']['ip'])
        notifies :run, 'execute[apply_keepalived_notify_nginx]', :delayed
      end

      # keepalived only runs a notify script on a transition: a script that chef changed
      # (a new REDIRECT, a new virtual ip) is run once so that it applies now. It sets
      # the state of this node (virtual ip or not), the same for master and backup
      execute 'apply_keepalived_notify_nginx' do
        command '/usr/lib/redborder/bin/rb_keepalived_backup_notify_nginx.sh'
        only_if 'systemctl is-active --quiet keepalived'
        action :nothing
      end
    end

    # Every node has the IPVS virtual servers loaded, not only the VRRP master. A packet
    # that the master forwards (LVS DR) to a backup still has the VIP as destination, so
    # the backup's IPVS would balance it again and the packet would loop between nodes.
    # The notify scripts add an iptables REDIRECT on the nodes without the VIP: it
    # rewrites the destination to a local IP before IPVS sees it, so the local
    # service gets the packet.
    %w(redborder-netflow2kafka redborder-sflow2kafka redborder-syslog2kafka).each do |svc|
      vip = virtual_ips.dig('external', svc, 'ip')
      next if vip.nil?

      %w(master backup).each do |state|
        template "/usr/lib/redborder/bin/rb_keepalived_#{state}_notify_#{svc}.sh" do
          cookbook 'keepalived'
          source 'notify.erb'
          owner 'root'
          group 'root'
          mode '0755'
          retries 2
          variables(vip: vip)
          notifies :run, "execute[apply_keepalived_notify_#{svc}]", :delayed
        end
      end

      # Changed scripts are run once, as for nginx
      execute "apply_keepalived_notify_#{svc}" do
        command "/usr/lib/redborder/bin/rb_keepalived_backup_notify_#{svc}.sh"
        only_if 'systemctl is-active --quiet keepalived'
        action :nothing
      end
    end

    # Leftovers from before sfacctd was replaced by redborder-sflow2kafka
    %w(master backup).each do |state|
      file "/usr/lib/redborder/bin/rb_keepalived_#{state}_notify_sfacctd.sh" do
        action :delete
      end
    end

    unless virtual_ips['internal']['postgresql']['ip'].nil?
      postgresql_vrrp = virtual_ips['internal']['postgresql']['ip']
      postgresql_iface = virtual_ips['internal']['postgresql']['iface']

      template '/usr/lib/redborder/bin/rb_keepalived_master_notify_postgresql.sh' do
        cookbook 'keepalived'
        source 'notify_master_postgresql.erb'
        owner 'root'
        group 'root'
        mode '0755'
        retries 2
        variables(virtual_ip: postgresql_vrrp, iface: postgresql_iface)
      end

      template '/usr/lib/redborder/bin/rb_keepalived_backup_notify_postgresql.sh' do
        cookbook 'keepalived'
        source 'notify_backup_postgresql.erb'
        owner 'root'
        group 'root'
        mode '0755'
        retries 2
        variables(virtual_ip: postgresql_vrrp, iface: postgresql_iface)
      end

      execute 'set_keepalived_permissive' do
        command 'semanage permissive -a keepalived_t'
        action :run
        not_if { shell_out('semanage permissive -l').stdout.include?('keepalived_t') }
      end
    end

    # The notify scripts call firewall-cmd (notify.erb), which keepalived_t may not run
    # (D-Bus to firewalld): they run as keepalived_unconfined_script_t, the type of the
    # policy for the scripts of keepalived
    notify_scripts_fcontext = '/usr/lib/redborder/bin/rb_keepalived_.*_notify_.*\\.sh'
    execute 'label_keepalived_notify_scripts' do
      command "semanage fcontext -a -t keepalived_unconfined_script_exec_t '#{notify_scripts_fcontext}'"
      only_if 'selinuxenabled'
      not_if { shell_out('semanage fcontext -l -C').stdout.include?('rb_keepalived_') }
    end

    execute 'restorecon_keepalived_notify_scripts' do
      command 'restorecon /usr/lib/redborder/bin/rb_keepalived_*_notify_*.sh'
      only_if 'selinuxenabled'
      only_if { Dir.glob('/usr/lib/redborder/bin/rb_keepalived_*_notify_*.sh').any? { |f| !shell_out('ls', '-Z', f).stdout.include?('keepalived_unconfined_script_exec_t') } }
    end

    template '/etc/keepalived/keepalived.conf' do
      cookbook 'keepalived'
      source 'keepalived.conf.erb'
      owner 'root'
      group 'root'
      mode '0644'
      retries 2
      notifies :reload, 'service[keepalived]'
      variables(
        vrrp_password: vrrp_secrets['pass'],
        managers: managers,
        start_id: vrrp_secrets['start_id'],
        balanced_services: balanced_services,
        virtual_ips: virtual_ips,
        virtual_ips_per_ip: virtual_ips_per_ip,
        has_any_virtual_ip: has_any_virtual_ip,
        manager_services: manager_services,
        ipmgt: ipmgt,
        iface: iface,
        ipsync: ipaddress_sync,
        managers_per_service: managers_per_service,
        unicast_config: unicast_config,
        sync_iface_name: interface_for_ip(ipaddress_sync)
      )
    end

    # LVS DR: the balanced VIPs are on lo:N, so the real servers must not answer ARP
    # for them nor use them as source in their ARP requests
    sysctl 'net.ipv4.conf.all.arp_ignore' do
      value 1
    end

    sysctl 'net.ipv4.conf.all.arp_announce' do
      value 2
    end

    ips_added = {}
    node['redborder']['manager']['balanced'].each_with_index do |balance, iface_index|
      if !virtual_ips['external'][balance['service']].nil? && manager_services[balance['service']] && virtual_ips['external'][balance['service']]['ip'] != virtual_ips['external'][balance['service']]['physical_ip'] && !virtual_ips['external'][balance['service']]['ip'].nil? && ips_added[virtual_ips['external'][balance['service']]['ip']].nil? && virtual_ips['external'][balance['service']]['enable']
        ips_added[virtual_ips['external'][balance['service']]['ip']] = balance['service']
        template "/etc/sysconfig/network-scripts/ifcfg-lo\:#{iface_index}" do
          retries 2
          source 'ifcfg-lo.erb'
          owner 'root'
          group 'root'
          mode '0644'
          retries 2
          cookbook 'keepalived'
          variables(index: iface_index, ip: virtual_ips['external'][balance['service']]['ip'])
          notifies :run, 'execute[rb_create_lo.sh]', :delayed
        end
      elsif ::File.exist?("/etc/sysconfig/network-scripts/ifcfg-lo\:#{iface_index}")
        file "/etc/sysconfig/network-scripts/ifcfg-lo:#{iface_index}" do
          action :delete
          notifies :run, 'execute[rb_create_lo.sh]', :delayed
        end
      end
    end

    execute 'rb_create_lo.sh' do
      command '/usr/lib/redborder/bin/rb_create_lo.sh'
      action :nothing
    end

    # The unit of the package has no Restart: a keepalived that died stayed stopped
    directory '/etc/systemd/system/keepalived.service.d' do
      owner 'root'
      group 'root'
      mode '0755'
    end

    file '/etc/systemd/system/keepalived.service.d/20-restart.conf' do
      content "# Generated by Chef (cookbook-keepalived)\n[Service]\nRestart=on-failure\nRestartSec=5\n"
      owner 'root'
      group 'root'
      mode '0644'
      notifies :run, 'execute[keepalived_restart_daemon_reload]', :immediately
    end

    execute 'keepalived_restart_daemon_reload' do
      command 'systemctl daemon-reload'
      action :nothing
    end

    service 'keepalived' do
      service_name 'keepalived'
      ignore_failure true
      supports status: true, reload: true, restart: true, enable: true
      action [:start, :enable]
    end

    Chef::Log.info('keepalived cookbook has been processed')
  rescue => e
    Chef::Log.error(e.message)
  end
end

action :remove do
  begin
    execute 'remove_keepalived_permissive' do
      command 'semanage permissive -d keepalived_t'
      action :run
      only_if { shell_out('semanage permissive -l').stdout.include?('keepalived_t') }
    end

    service 'keepalived' do
      supports stop: true
      action [:disable, :stop]
    end

    file '/etc/systemd/system/keepalived.service.d/20-restart.conf' do
      action :delete
      notifies :run, 'execute[keepalived_restart_daemon_reload_remove]', :immediately
    end

    execute 'keepalived_restart_daemon_reload_remove' do
      command 'systemctl daemon-reload'
      action :nothing
    end

    Chef::Log.info('keepalived cookbook has been processed')
  rescue => e
    Chef::Log.error(e.message)
  end
end
