# Setup

## Build iPXE artifacts

```bash
make build-ipxe PXE_SERVER_URL=http://192.168.2.1
make sync-ipxe
```

## Deploy

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
make deploy ENV=testing
```

## Validate

- BIOS clients should receive `pxelinux.0` (backed by `undionly.kpxe`)
- UEFI clients should receive `ipxe.efi`
- iPXE should chain to `http://<pxe-server>/ipxe/install.ipxe`
