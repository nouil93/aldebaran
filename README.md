# Aldebaran

Aldebaran is a compact infrastructure automation project for standing up a **PXE / iPXE server** that boots Linux installers over **HTTP**.  
The main design goal is simple and practical:

- deliver the first-stage iPXE binaries by **TFTP**
- chain into an **HTTP-served iPXE menu**
- fetch kernels, initrds, kickstarts, preseeds, and cloud-init data **directly over HTTP**

This keeps the lab easy to operate while still showing real infrastructure value: DHCP, TFTP, HTTP, iPXE, and Ansible-driven deployment.

## Why this project is interesting

This repository is useful as both a homelab tool and a portfolio project because it demonstrates:

- Ansible-based infrastructure automation
- PXE / iPXE provisioning
- direct kernel and initrd boot over HTTP
- reproducible lab and testing inventories
- installer automation with preseed, kickstart, and cloud-init

## Architecture

```text
DHCP / PXE client
   |
   |  PXE / DHCP options
   v
TFTP server
   |
   |  ipxe.efi / undionly.kpxe
   v
iPXE runtime
   |
   |  chain http://<pxe-server>/ipxe/install.ipxe
   v
HTTP server
   |
   |-- iPXE menu
   |-- Ubuntu preseed / autoinstall data
   |-- CentOS kickstart
   |-- Arch bootstrap script
   |-- artwork / supporting assets
   v
Target host boots installer directly from HTTP resources
```

## Repository layout

```text
.
├── Makefile
├── ansible.cfg
├── ansible/
│   ├── gateway_lab.yml
│   ├── gateway_testing.yml
│   ├── group_vars/
│   ├── inventories/
│   └── roles/aldebaran/
├── data/
│   ├── arch/
│   ├── centos/
│   ├── ipxe/
│   └── ubuntu/
└── docs/
```

## Key feature: direct HTTP boot

The project keeps the valuable part of the original lab intact: **after the first PXE hand-off, the boot flow moves to HTTP**.

Example from `data/ipxe/install.ipxe`:

```ipxe
kernel ${base}/vmlinuz initrd=initrd autoinstall ip=dhcp ds=nocloud-net;s=${seedfrom}
initrd ${base}/initrd
boot
```

That pattern is fast, simple to debug, and easier to scale than serving everything through TFTP.

## Quick start

### 1. Build iPXE binaries

```bash
make build-ipxe PXE_SERVER_URL=http://192.168.2.1
```

This produces:

- `build/ipxe.efi`
- `build/undionly.kpxe`
- `build/ipxe.iso`

### 2. Sync the built artifacts into the Ansible role

```bash
make sync-ipxe
```

### 3. Review inventory and variables

Edit:

- `ansible/group_vars/all.yml`
- `ansible/inventories/testing.yml`

### 4. Deploy the PXE / iPXE server

```bash
make deploy ENV=testing
```

## Main variables

The deployment is driven by a few simple variables stored in `ansible/group_vars/all.yml`:

- `pxe_server_ip`: IP address of the PXE server
- `pxe_server_url`: base HTTP URL used inside iPXE and installer configs
- `wwwroot`: HTTP document root
- `tftp_root`: TFTP document root

## Supported boot patterns

The menu currently demonstrates:

- Ubuntu 18.04 preseed
- Ubuntu 20.04 autoinstall
- Ubuntu 22.04 autoinstall placeholder
- CentOS 7 kickstart
- Arch Linux bootstrap over HTTP

## Notes before publishing

A few files were intentionally sanitized for public release:

- hardcoded passwords were removed or replaced
- private hostnames and domains were generalized
- some environment-specific bootstrap logic was turned into placeholders

Before using this in production, review:

- DHCP ranges
- boot menu entries
- installer automation content
- SSH keys / credentials
- package mirrors

## Roadmap

- add Rocky Linux / RHEL 9 examples
- add Debian preseed or autoinstall support
- add a small validation playbook
- add screenshots or boot-flow diagrams

## License

GPL-3.0
