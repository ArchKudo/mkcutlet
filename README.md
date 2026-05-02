# mkcutlet

Create an offline bundle for the latest minknow release.

## Requirements

On remote computer ensure:
- Is running a flavour of Ubuntu (e.g. Ubuntu 24.04)
- is connected to the internet, 
- and has about 8 GB of storage space available.

```
apt update -y 
apt install -y docker.io make git
```

## Usage:

On remote computer

```
git clone https://github.com/ArchKudo/mkcutlet.git

cd mkcutlet

make build

# Copies it in the root directory of the connected usb drive

cp dist/bundle_*.zip /media/usb0/

# Delete artifacts from the remote computer once copied to usb
make clean
```


To install on an offline device:

```
mkdir -p /data/bundle
unzip "/media/usb0/bundle_*.zip" -d /data/bundle
apt install -y --no-install-recommends "/data/bundle/*.deb"
```

Check status:

```
systemctl status minknow.service doradod.service
```
