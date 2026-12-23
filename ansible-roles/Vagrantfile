# frozen_string_literal: true

Vagrant.configure("2") do |config|
  config.vm.box = ENV.fetch("LAB_BOX", "bento/ubuntu-24.04")
  config.vm.box_version = ENV.fetch("LAB_BOX_VERSION", "202510.26.0")
  config.vm.boot_timeout = 600
  config.vm.graceful_halt_timeout = 60
  config.ssh.insert_key = true
  config.ssh.keep_alive = true
  config.vm.synced_folder ".", "/vagrant", disabled: true

  config.vm.define "server", primary: true do |server|
    server.vm.hostname = "linux-lab"
    server.vm.network "private_network", ip: "192.168.56.20"

    server.vm.provider "virtualbox" do |virtualbox|
      virtualbox.name = "linux-infrastructure-lab"
      virtualbox.gui = false
      virtualbox.memory = 1024
      virtualbox.cpus = 1
    end
  end
end
