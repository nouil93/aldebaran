# Architecture

Aldebaran uses a classic but effective PXE design:

1. DHCP advertises the boot filename and next server.
2. TFTP serves `ipxe.efi` or `undionly.kpxe`.
3. iPXE chains into `http://<pxe-server>/ipxe/install.ipxe`.
4. Installer assets are fetched directly over HTTP.

This approach avoids pushing large files through TFTP and keeps menu logic versioned in the repository.
