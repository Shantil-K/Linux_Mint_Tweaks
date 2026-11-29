# Unplugged Ethernet Route Fix

If the laptop has been on Ethernet and the cable is unplugged, the router page (`192.168.0.1`) and other devices on the local network can stop responding even though Wi-Fi and the internet still work.

## Why it happens

When the cable is pulled, the Ethernet port's routes stay in the routing table, marked `linkdown`. Ethernet has a better metric than Wi-Fi (100 vs 600), and by default the kernel still uses `linkdown` routes, so traffic for `192.168.0.0/24` is sent to the dead cable:

```
$ ip route
192.168.0.0/24 dev enp3s0 ... metric 100 linkdown   <- still wins
192.168.0.0/24 dev wlo1   ... metric 600
$ ip route get 192.168.0.1
192.168.0.1 dev enp3s0 ...                          <- wrong interface
```

Internet traffic keeps working because the Wi-Fi default route is the one in use, so only the local network breaks.

## Fix (permanent)

Setting `ignore_routes_with_linkdown = 1` makes the kernel skip routes on interfaces with no carrier. Wi-Fi is used while the cable is unplugged, and Ethernet takes over again as soon as it is plugged back in.

```bash
./ignore_linkdown_routes.sh enable     # turn on now and on every boot
./ignore_linkdown_routes.sh            # show status
./ignore_linkdown_routes.sh disable    # undo
```

### Manual commands
```bash
sudo tee /etc/sysctl.d/99-ignore-linkdown-routes.conf >/dev/null <<'CONF'
net.ipv4.conf.all.ignore_routes_with_linkdown = 1
net.ipv4.conf.default.ignore_routes_with_linkdown = 1
net.ipv6.conf.all.ignore_routes_with_linkdown = 1
net.ipv6.conf.default.ignore_routes_with_linkdown = 1
CONF
for f in /proc/sys/net/ipv*/conf/*/ignore_routes_with_linkdown; do echo 1 | sudo tee "$f" >/dev/null; done
```

## Quick workaround (one time)

Without the fix, disconnecting the unplugged port clears its routes:

```bash
nmcli device disconnect enp3s0     # reconnect later with: nmcli device connect enp3s0
```

## Verify

```bash
sysctl net.ipv4.conf.all.ignore_routes_with_linkdown   # = 1
ip route get 192.168.0.1                                # should say dev wlo1 while unplugged
```
