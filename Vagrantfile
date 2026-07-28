# frozen_string_literal: true

Vagrant.require_version ">= 2.4.0"

LAB_BOX = ENV.fetch("LAB_BOX", "bento/ubuntu-24.04")
KEY_DIR = File.expand_path(".lab-keys", __dir__)
PRIVATE_KEY = File.join(KEY_DIR, "ansible")
PUBLIC_KEY = "#{PRIVATE_KEY}.pub"

unless File.exist?(PRIVATE_KEY) && File.exist?(PUBLIC_KEY)
  abort <<~MSG
    Lab SSH key not found.
    Run one of these first:
      Linux/macOS/Git Bash: bash scripts/generate-lab-key.sh
      Windows PowerShell:   powershell -ExecutionPolicy Bypass -File scripts/generate-lab-key.ps1
  MSG
end

NODES = {
  "control" => { ip: "192.168.56.10", memory: 1536, cpus: 1 },
  "web1"    => { ip: "192.168.56.11", memory: 1024, cpus: 1, host_port: 8081 },
  "web2"    => { ip: "192.168.56.12", memory: 1024, cpus: 1, host_port: 8082 }
}.freeze

Vagrant.configure("2") do |config|
  config.vm.box = LAB_BOX
  config.vm.box_check_update = false
  config.vm.boot_timeout = 600

  NODES.each do |name, spec|
    config.vm.define name, primary: (name == "control") do |node|
      node.vm.hostname = name
      node.vm.network "private_network", ip: spec[:ip]

      if spec[:host_port]
        node.vm.network "forwarded_port",
                        guest: 80,
                        host: spec[:host_port],
                        host_ip: "127.0.0.1",
                        auto_correct: true
      end

      node.vm.provider "virtualbox" do |vb|
        vb.name = "linux-lab-#{name}"
        vb.memory = spec[:memory]
        vb.cpus = spec[:cpus]
        vb.gui = false
      end

      node.vm.provision "file", source: PUBLIC_KEY, destination: "/tmp/lab_ansible.pub"
      node.vm.provision "shell",
                        path: "scripts/bootstrap-node.sh",
                        args: [name, spec[:ip]],
                        privileged: true

      if name == "control"
        node.vm.provision "file", source: PRIVATE_KEY, destination: "/tmp/lab_ansible"
        node.vm.provision "shell",
                          path: "scripts/bootstrap-control.sh",
                          privileged: true
      end
    end
  end
end
