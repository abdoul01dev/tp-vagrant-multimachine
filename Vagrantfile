Vagrant.configure("2") do |config|
  config.vm.box = "ubuntu/focal64"

  machines = {
    "lb" => "192.168.56.10",
    "web1" => "192.168.56.11",
    "web2" => "192.168.56.12",
    "db-master" => "192.168.56.13",
    "db-slave" => "192.168.56.14",
    "monitoring" => "192.168.56.15",
    "client" => "192.168.56.16"
  }

  machines.each do |name, ip|
    config.vm.define name do |machine|
      machine.vm.hostname = name
      machine.vm.network "private_network", ip: ip
      machine.vm.provider "virtualbox" do |vb|
        vb.memory = 1024
        vb.cpus = 1
      end

      case name
      when "lb"
        machine.vm.network "forwarded_port", guest: 80, host: 8081
        machine.vm.provision "shell", path: "scripts/setup_lb.sh"
      when "web1", "web2"
        machine.vm.provision "shell", path: "scripts/setup_web.sh"
      when "db-master"
        machine.vm.provision "shell", path: "scripts/setup_db_master.sh"
      when "db-slave"
        machine.vm.provision "shell", path: "scripts/setup_db_slave.sh"
      when "monitoring"
        # Prometheus
        machine.vm.network "forwarded_port", guest: 9090, host: 9090

        # Grafana
        machine.vm.network "forwarded_port", guest: 3000, host: 3000
        machine.vm.provision "shell", path: "scripts/setup_monitoring.sh"
      when "client"
        machine.vm.provision "shell", path: "scripts/setup_client.sh"
      end
    end
  end
end

