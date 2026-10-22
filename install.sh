#!/usr/bin/env bash

set -x

gns3() {
  sudo apt update
  python3 -m venv ~/gns3-venv
  source ~/gns3-venv/bin/activate
  pip install gns3-server==2.2.61
}
docker() {
  for pkg in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do sudo apt-get remove $pkg; done
  # Add Docker's official GPG key:
  sudo apt-get update
  sudo apt-get install ca-certificates curl
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc

  # Add the repository to Apt sources:
  echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
      $(. /etc/os-release && echo "$VERSION_CODENAME") stable" |
    sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
  sudo apt-get update
  sudo apt-get install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  sudo groupadd docker
  sudo usermod -aG docker $USER
  newgrp docker
}
libvirt() {
  sudo apt update
  sudo apt install -y libvirt-daemon-system libvirt-clients qemu-kvm bridge-utils
}
ubridge() {
  # must be executed in repo directory
  sudo apt update
  sudo apt install -y git build-essential libpcap-dev libcap2-bin

  if [ ! -d ubridge/.git ]; then
    git clone https://github.com/GNS3/ubridge.git ubridge || exit 1
  fi

  cd ubridge || return 1

  git fetch --tags origin
  git checkout --detach v1.2.3

  make
  sudo make install

  # create uBridge group
  if ! getent group ubridge >/dev/null; then
    sudo groupadd ubridge
  fi
}
packages() {
  sudo apt install make wget python3 konsole
  python_version=$(python3 -V 2>&1 | awk '{print $2}' | cut -d '.' -f 1,2)
  sudo apt install $(echo "python$python_version-venv")
}
add_groups() {
  for gname in ubridge libvirt docker; do
    sudo usermod -aG "$gname" $USER;newgrp "$gname"
  done
}

"$@"
