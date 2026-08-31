# Kali Linux using Podman

The purpose of this document is to outline the use of Kali linux as a container on macOS.  Rather than use traditional virtualization software (VMWare Workstation, VirtualBox), use open source container technology to support use of the Kali distribution.  

This README outlines using Podman with Kali Linux on macOS (ARM).  The emphasis with this write-up is for Kali access using the commandline.  For a GUI based approach, have a look at [Steve Schofields's Kali RDP write-up](https://github.com/steveschofield/build-beginner-ethical-hacking-environment/tree/main/kali-rdp-container).

## Kali Container Build

### Build Kali Image

This step builds a container image named `kali`.  THis may be confusing (`kali`) as we create an instance of the container image also named `kali`.  We define a custom image tag (`IMAGE_TAG`) as an environment variable to assit with version control of the distribution over time.

```shell
export IMAGE_TAG=2025.07
#or
export IMAGE_TAG=`date '+%Y.%m'`

podman machine start

podman build -t kali:${IMAGE_TAG} .

podman images
--
REPOSITORY                        TAG         IMAGE ID      CREATED         SIZE
localhost/kali                    2025.07     9c7ee78c9984  36 minutes ago  1.01 GB
docker.io/kalilinux/kali-rolling  latest      c49548ab67e7  4 days ago      149 MB
```

### Create Kali Container

When you *run* the container in *detached* mode, we cause the container to run in the background.  This will persist until you *stop* the podman machine, shutdown your computer systems or reboot.

Also note, use `--network [YOUR NETWORK]` if you wish to attach to a custom network in your Podman configuration.  You may need to do this to avoid conflicts with overlapping subnets.  In the following I have setup a small subnet in the Class-C range of addresses and named it as such.  Omit this line if you wish to use the default network `podman`.

```shell
podman network create --subnet 192.168.180.0/23 class-c
```

```shell
podman run --name kali --hostname podman \
  --interactive --tty --detach \
  --network class-c \
  --cap-add=NET_RAW --cap-add=NET_ADMIN \
  --volume "$PWD:/home/kali/shared:Z" \
  kali:${IMAGE_TAG}

# used for CloudCon '25
podman run --name kali --hostname podman \
  --interactive --tty --detach \
  --network class-c \
  --cap-add=NET_RAW --cap-add=NET_ADMIN \
  --volume "/Users/jason/CloudCon:/home/kali/CloudCon:Z" \
  --volume "/Users/jason/Development:/home/kali/Development:Z" \
  kali:${IMAGE_TAG}

podman ps -a
--
CONTAINER ID  IMAGE                   COMMAND     CREATED         STATUS         PORTS       NAMES
c6eaad7f25c4  localhost/kali:2025.07  bash        12 seconds ago  Up 12 seconds              kali
```

### Access Kali Container

You would run `start`, `attach`, or `stop` depending on need.

```shell
podman start kali

podman attach kali

podman stop kali
```

### Remove Kali Container and Image

```shell
# remove container named 'kali'
podman rm kali

# remove image named 'kali' using the tag '2025.07'
podman rmi kali:2025.07
```

## Miscellaneous Kali Commands

Various commandline options.

```shell
# update os
sudo apt update; sudo apt upgrade

# version information of various tools
echo ""; openssl version; \
echo ""; nmap --version; \
echo ""; python3 --version \
echo ""; pyenv --version \
echo ""; poetry --version

# nmap scan cloudcon web site for certificates
#   Note: -v required to display x.509 PEM
nmap -sT -p 443 --script ssl-cert,ssl-enum-ciphers $host_or_ip -v

nmap -sT -p 443 --script ssl-cert,ssl-enum-ciphers --script-args=tls.servername=$domain $domain -v

```