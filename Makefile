PROJECT          := aldebaran
ENV              ?= testing
BUILD_DIR        ?= build
IPXE_DIR         := $(BUILD_DIR)/ipxe
SYSLINUX_VERSION ?= 6.03
SYSLINUX_URL     := https://mirrors.edge.kernel.org/pub/linux/utils/boot/syslinux/syslinux-$(SYSLINUX_VERSION).tar.xz
PXE_SERVER_URL   ?= http://192.168.2.1

ANSIBLE_PLAYBOOK := ansible-playbook -i ansible/inventories/$(ENV).yml
ANSIBLE_ARGS     ?=

.DEFAULT_GOAL := help

.PHONY: help
help:
	@echo "Aldebaran - PXE / iPXE automation"
	@echo ""
	@echo "Targets:"
	@echo "  make build-ipxe PXE_SERVER_URL=http://192.168.2.1"
	@echo "  make sync-ipxe"
	@echo "  make deploy ENV=testing"
	@echo "  make ping ENV=testing"
	@echo "  make clean"

$(BUILD_DIR):
	@mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/config.ipxe: | $(BUILD_DIR)
	@printf '%s\n' '#!ipxe' 'dhcp' 'chain $(PXE_SERVER_URL)/ipxe/install.ipxe' > $@

$(IPXE_DIR): | $(BUILD_DIR)
	@test -d $(IPXE_DIR) || git clone https://github.com/ipxe/ipxe.git $(IPXE_DIR)

$(BUILD_DIR)/syslinux.tar.xz: | $(BUILD_DIR)
	@test -f $@ || wget -O $@ $(SYSLINUX_URL)

$(BUILD_DIR)/syslinux-$(SYSLINUX_VERSION): $(BUILD_DIR)/syslinux.tar.xz
	@test -d $@ || tar -C $(BUILD_DIR) -xf $(BUILD_DIR)/syslinux.tar.xz

.PHONY: build-ipxe
build-ipxe: $(BUILD_DIR)/config.ipxe $(IPXE_DIR) $(BUILD_DIR)/syslinux-$(SYSLINUX_VERSION)
	cp $(BUILD_DIR)/config.ipxe $(IPXE_DIR)/src/config.ipxe
	sed -i 's#//\(#define CONSOLE_FRAMEBUFFER\)#\1#' $(IPXE_DIR)/src/config/console.h
	sed -i 's#//\(#define CONSOLE_CMD\)#\1#' $(IPXE_DIR)/src/config/general.h
	$(MAKE) -C $(IPXE_DIR)/src \
		EMBED=config.ipxe \
		ISOLINUX_BIN=$(abspath $(BUILD_DIR))/syslinux-$(SYSLINUX_VERSION)/bios/core/isolinux.bin \
		LDLINUX_C32=$(abspath $(BUILD_DIR))/syslinux-$(SYSLINUX_VERSION)/bios/com32/elflink/ldlinux/ldlinux.c32 \
		bin-x86_64-efi/ipxe.efi \
		bin/undionly.kpxe \
		bin/ipxe.iso
	cp $(IPXE_DIR)/src/bin-x86_64-efi/ipxe.efi $(BUILD_DIR)/ipxe.efi
	cp $(IPXE_DIR)/src/bin/undionly.kpxe $(BUILD_DIR)/undionly.kpxe
	cp $(IPXE_DIR)/src/bin/ipxe.iso $(BUILD_DIR)/ipxe.iso
	@echo "Built iPXE artifacts in $(BUILD_DIR)/"

.PHONY: sync-ipxe
sync-ipxe: build-ipxe
	cp $(BUILD_DIR)/ipxe.efi ansible/roles/aldebaran/files/ipxe.efi
	cp $(BUILD_DIR)/undionly.kpxe ansible/roles/aldebaran/files/undionly.kpxe
	@echo "Copied iPXE binaries into ansible/roles/aldebaran/files/"

.PHONY: ping
ping:
	$(ANSIBLE_PLAYBOOK) ansible/gateway_$(ENV).yml --tags always --list-hosts

.PHONY: deploy
deploy:
	$(ANSIBLE_PLAYBOOK) ansible/gateway_$(ENV).yml $(ANSIBLE_ARGS)

.PHONY: clean
clean:
	rm -rf $(BUILD_DIR)
