# GothX: a generator of customizable, legitimate and malicious IoT network traffic

This repository is a fork of the network traffic generator [GothX](https://github.com/fukuda-lab/GothX) 
(M. Poisson, K. Fukuda, and R. Carnier, "GothX: a generator of customizable, legitimate and malicious IoT network traffic," 
in CSET '24: Proceedings of the 17th Cyber Security Experimentation and Test Workshop, 
[https://doi.org/10.1145/3675741.3675753](https://doi.org/10.1145/3675741.3675753))

The repository was specifically modified to work within an Ubuntu 22.04.5 LTS VM running via multipass (1.16.4+mac) on 
a Mac M3 chip and MacOS 26. The VM runs GNS3 and Docker headlessely, with the Mac's native GNS3 client (2.2.61) pointed 
at the VM's IP as a remote server. The GothX Python scripts are hardcoded to talk to GNS3's v2 REST API.

# Table of contents

# Table of contents

- [GothX: a generator of customizable, legitimate and malicious IoT network traffic](#gothx-a-generator-of-customizable-legitimate-and-malicious-iot-network-traffic)
- [Download the datasets generated with GothX](#download-the-datasets-generated-with-gothx)
- [Installation](#installation)
  - [1 Install](#1-install)
    - [1.1 Install Multipass](#11-install-multipass)
    - [1.2 Launch Ubuntu VM](#12-launch-ubuntu-vm)
    - [1.3 Shell into the VM](#13-shell-into-the-vm)
    - [1.4 Install Git and clone repository](#14-install-git-and-clone-repository)
    - [1.5 Install packages `make wget python3 konsole python3X-venv`](#15-install-packages-make-wget-python3-konsole-python3x-venv)
    - [1.6 Install gns3-server](#16-install-gns3-server)
    - [1.7 Create GNS3 config file](#17-create-gns3-config-file)
    - [1.8 (Re)Install docker](#18-reinstall-docker)
    - [1.9 Install libvirt](#19-install-libvirt)
    - [1.10 Build uBridge (v1.2.3) from source](#110-build-ubridge-v123-from-source)
    - [1.11 Add user to the required groups `ubridge libvirt docker`](#111-add-user-to-the-required-groups-ubridge-libvirt-docker)
    - [1.12 Install `qemu-system-x86_64`](#112-install-qemu-system-x86_64)
  - [2 Python virtual environment](#2-python-virtual-environment)
  - [3 Template creation](#3-template-creation)
    - [3.1 Build Docker images](#31-build-docker-images)
      - [3.1 Alternative A: SINETStream topology](#31-alternative-a-sinetstream-topology)
      - [3.1 Alternative B: Gotham topology](#31-alternative-b-gotham-topology)
  - [4 GNS Client](#4-gns-client)
    - [4.1 Install the GNS3 Mac client (v2.2.61)](#41-install-the-gns3-mac-client-v2261)
    - [4.2 Open VM as a remote server in the Mac client](#42-open-vm-as-a-remote-server-in-the-mac-client)
  - [5 Templates creation](#5-templates-creation)
    - [5.1 Docker templates creation](#51-docker-templates-creation)
    - [5.2 verify the created templates](#52-verify-the-created-templates)
    - [5.3 Create router template (manually with gui or automatically without gui)](#53-create-router-template-manually-with-gui-or-automatically-without-gui)
      - [Option1: Create router template manually](#option1-create-router-template-manually)
      - [Option2: Create router template automatically without gui](#option2-create-router-template-automatically-without-gui)
- [GothX usage](#gothx-usage)
  - [6 Topology builder](#6-topology-builder)
    - [6.1 Alternative A: SINETStream (and MQTTSet) topology](#61-alternative-a-sinetstream-and-mqttset-topology)
    - [6.1 Alternative B: Gotham topology](#61-alternative-b-gotham-topology)
  - [7 Scenario execution](#7-scenario-execution)
    - [7.1 Alternative A: SINETStream topology](#71-alternative-a-sinetstream-topology)
    - [7.1 Alternative B: Gotham topology](#71-alternative-b-gotham-topology)
  - [8 pcap labelling](#8-pcap-labelling)
- [Other](#Other)
  - [Possible HTTP error 409 Client Error](#possible-http-error-409-client-error)

# Download the datasets generated with GothX

[You can download already generated datasets here.](https://files.inria.fr/aware/gothx-datasets.html)
More details about labels, settings and command line used during the traffic generation are available in the [dataset_details](./dataset_details) directory

----
# Installation

## 1 Install

Read [the install.sh script](./install.sh) to see commands for installation.
Some commands in `install.sh` only work with Linux distributions using `apt-get`.
Adapt accordingly if your distribution uses another package manager.

### 1.1 Install Multipass

```shell
brew install --cask multipass 
```

Or follow the tool's specific [install instructions](https://canonical.com/multipass/install).

### 1.2 Launch Ubuntu VM

Unfortunately, this setup is limited to pure software CPU emulation; no hardware acceleration is possible. Because of this,
a relatively large number of CPUs and memory needs to be provisioned.

```bash
multipass launch --name gns3-server --cpus 9 --memory 15G --disk 40G 22.04
```

### 1.3 Shell into the VM

```bash
multipass shell gns3-server
```

### 1.4 Install Git and clone repository

```bash
sudo apt install git 
```

```bash
gh auth login
```

```bash
gh repo clone gerezk/GothX-arm64 && cd GothX-arm64
```

### 1.5 Install packages `make wget python3 konsole python3X-venv`
```bash
./install.sh packages
```

### 1.6 Install gns3-server
```bash
./install.sh gns3
```

GNS3's PPA doesn't publish gns3-server packages for arm64. Instead, pip is used to install gns3-server in a venv.

### 1.7 Create GNS3 config file

```bash
chmod +x create_gns3_config.sh && ./create_gns3_config.sh
```

### 1.8 (Re)Install docker
```bash
./install.sh docker
```

### 1.9 Install libvirt

```bash
./install.sh libvirt
```

### 1.10 Build uBridge (v1.2.3) from source

```bash
./install.sh ubridge
```

### 1.11 Add user to the required groups `ubridge libvirt docker`
```bash
./install.sh groups
```
If the user is not correctly added to the groups, restart the machine.

**Notes:**
- For large topologies with many nodes (containers, VMs) you might need to increase the maximum number of open file descriptors (in the machine running GNS3) to start all the nodes simultaneously. 
  - Check the current limit with `ulimit -n`
  - Increase the current limit (to 2048 e.g.) with `ulimit -n 2048`

### 1.12 Install `qemu-system-x86_64`

This is the binary that emulates an x86_64 CPU.

```bash
sudo apt update && sudo apt install -y qemu-system-x86
```

---

## 2 Python virtual environment

Create a Python virtual environment to install the Python dependencies of the project (requires the `python3X-venv` package). To interact with the project, activate the virtual environment.

Inside the project's repository directory, run:

```
$ python3 -m venv venv
$ source venv/bin/activate
(venv) $ pip install -r requirements.txt
```

## 3 Template creation

- If you want to build and run the **SINETStream** topology, follow instructions about **Alternative A** 
- If you want to build and run the **Gotham** topology, follow instructions about **Alternative B** 
- Some instructions must be followed regardless of the chosen topology (marked with `Alternative A and B`).
- We do not guarantee good execution of Gotham related code (Alternative B)

### 3.1 Build Docker images

All the Dockerfiles and the dependencies that describe the emulated nodes (IoT devices, servers, attackers) are inside the `../Dockerfiles` directory. 
The build process of some Docker images depend on other images; instead of building them manually, the project includes a `Makefile` to automate the process.

The Docker files in the following directories had to be modified in order to work within the architecture constraints:
1. `../malware/metasploit/`
2. `../malware/mqtt_malaria/`
3. `../malware/scanner/`
4. `../mqtt-connect-kafka/client_connect/`

Additionally, `openvswitch.tar.gz` is an ARM64 replacement archive. In the original repository, it was AMD64. Using the
original archive led to failures in initializing the bridges and interfaces, even under emulation.

#### First create this directory
```bash
~/GothX$ mkdir buildstatus
```

#### 3.1 Alternative A: SINETStream topology
Build necessary docker images with
```bash
$ make sinetstream
```

#### 3.1 Alternative B: Gotham topology
Run `make` to automatically build all the Docker images in the correct order:
```
$ make
```
Currently `make` alone fails with

```text
docker build --file Dockerfiles/malware/Mirai/Dockerfile.builder --tag iotsim/mirai-builder Dockerfiles/malware/Mirai
[...]
Step 5/25 : RUN git clone https://github.com/jgamblin/Mirai-Source-Code.git
 ---> Using cache
 ---> fb4b9797e4ee
Step 6/25 : RUN mkdir go &&    go get github.com/go-sql-driver/mysql &&    go get github.com/mattn/go-shellwords
 ---> Running in 0739859c03c6
# filippo.io/edwards25519
go/src/filippo.io/edwards25519/scalar.go:166:53: cannot convert x (type []byte) to type *[32]byte
The command '/bin/sh -c mkdir go &&    go get github.com/go-sql-driver/mysql &&    go get github.com/mattn/go-shellwords' returned a non-zero code: 2
make: *** [Makefile:81: buildstatus/Mirai_builder] Error 2

```

### Notes
This `make` can take a long time (approx 30 min depending on the host and network speed); you can parallelize the build process running make with the `-j` flag.

If you modify any Dockerfile, configuration file, program or any other file inside the `./Dockerfiles` directory, run `make` again. It will rebuild the updated images and other images that depend on them.

## 4 GNS Client

### 4.1 Install the GNS3 Mac client (v2.2.61)

The correct install can be found here: https://github.com/GNS3/gns3-gui/releases/tag/v2.2.61. Note that the versions of
gns3-server and the Mac client must match.

### 4.2 Open VM as a remote server in the Mac client

- In the VM within the gns3-venv, run `gns3server --host 0.0.0.0` to have gns3-server listen to all interfaces, not just localhost
- Get the VM's IP using `multipass info gns3-server`
- On the client, uncheck 'Enable local server' in Preferences > Server
- Enter the VM's IP and pot 3080

If everything goes well, the VM will show up under the 'Servers Summary.'

## 5 Templates creation

### 5.1 Docker templates creation
Inside the `./src` directory run:
```
(venv) $ python3 create_templates.py
```
### 5.2 verify the created templates
You can verify the created templates in GNS3 select: Preferences > Docker > Docker containers

![gns3 templates](img/gns3_templates.png)

### 5.3 Create router template (manually with gui or automatically without gui)

Inside the project's repository directory, run:
```bash
make vyosiso
```

The VyOS image that is downloaded is an x86_64 image, but the host CPU is arm64. This means the router node will run under 
pure software emulation (QEMU's TCG mode), not hardware-accelerated. Emulation overhead could make the routers sluggish.

The artifacts (a .iso file and a .qcow2 file) will be downloaded into the home directory. 

#### Option1: Create router template manually
Follow the instructions to import appliances in GNS3 https://docs.gns3.com/docs/using-gns3/beginners/import-gns3-appliance/. The router appliance file is located at `./router/iotsim-vyos.gns3a`.

![gns3 install vyos appliance](img/gns3_installvyosappliance.png)

#### Option2: Create router template automatically without gui

Inside the project's repository directory, run:
```bash
(venv) $ ./install_import_appliance.sh
```

Inside the `src` directory, run:
```bash
(venv) $ python3 create_templates.py vyos_template
```

----
# GothX usage

## 6 Topology builder

GNS3 must be running.

#### 6.1 Alternative A: SINETStream (and MQTTSet) topology

- Optional: in [config_sinetstream.py](./src/config_sinetstream.py), choose a project name 

You can choose among various pre-configured topologies of different sizes.

| type of topology  | description                                        | composition                                 |
|-------------------|----------------------------------------------------|---------------------------------------------|
| sinetstream_small | recommended to get familiar with GothX             | 14 sensors, 3 MQTT brokers, 1 Kafka broker  | 
| sinetstream_big   | it is the topology represented on the image bellow | 115 sensors, 3 MQTT brokers, 1 Kafka broker |
| sinetstream_max   | maximum GothX topology without code modification   | 450 sensors, 3 MQTT brokers, 1 Kafka broker |
| mqttset           | topology used to reproduce MQTTSet `*`             | 10 sensors, 1 MQTT brokers                  |

`*` to reproduce MQTTSet [see this other instructions file](./README_MQTTSet.md).

- run a preconfigured tologoly (here `sinetstream_big`)

```bash
(venv) $ python3 create_topology_sinetstream.py sinetstream_big
```

Succesfully creating the topology may require multiple attempts due to some failure with setting up the routers.

Image shows topology `sinetstream_big` on GNS3 Graphical Interface
![topology image](./img/gns3_topology_sinetstream_big.png)

Creating the `sinetstream_small` topology will take about 15 minutes, if three routers can be concurrently set up.

#### 6.1 Alternative B: Gotham topology

Inside the `./src` directory run:
```bash
(venv) $ python3 create_topology_gotham.py
```

![gns3 topology](img/gns3_topology.png)

## 7 Scenario execution

GNS3 must be running.

#### 7.1 Alternative A: SINETStream topology

Inside the `src/` directory :

- in [config_sinetstream.py](./src/config_sinetstream.py), choose settings about the legitimate and malicious traffic that will be generated 
- run the scenario
```bash
(venv) $ python3 run_scenario_sinetstream.py
```

Scenario execution may be smoother if all nodes are started beforehand and wait about 5 minutes prior to running the script.

#### 7.1 Alternative B: Gotham topology

Inside the `src/` directory, run the scenario

```
(venv) $ python3 run_scenario_gotham.py
```

## 8 pcap labelling

1. from a pcap file, extract network flows with [CICFlowMeter](https://github.com/GintsEngelen/CICFlowMeter), you get a csv file with features
2. Use the script [labelling.py](./labelling.py) to add the labels of each attack step


# Other

#### Possible HTTP error 409 Client Error

You may need to **restart your user session to refresh user permissions**, in case you encounter error like one of the following

```text
uBridge is not available, path doesn't exist, or you just installed GNS3 and need to restart your user session to refresh user permissions.
```
or

```text
Traceback (most recent call last):
  File "~/gotham-iot-testbed/venv_gotham/lib/python3.12/site-packages/gns3fy/gns3fy.py", line 141, in http_call
    _response.raise_for_status()
  File "~/gotham-iot-testbed/venv_gotham/lib/python3.12/site-packages/requests/models.py", line 1024, in raise_for_status
    raise HTTPError(http_error_msg, response=self)
requests.exceptions.HTTPError: 409 Client Error: Conflict for url: http://localhost:3080/v2/projects/7666c9a4-ddc1-41e5-8c3d-5f235bd18073/nodes/faeece40-a02c-450c-8870-d7766b29b3bd/start
```
