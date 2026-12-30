# "Linux Mint" in the Boot Menu

Linux Mint's GRUB menu calls it **"Ubuntu"**. This changes the text to **"Linux Mint"**, including in *Advanced options*, and uses the Mint icon if your GRUB theme has one.

```bash
./install.sh
```

It tests the new menu before using it, and changes nothing if the test fails. To undo it:

```bash
./install.sh --uninstall
```

Tested on Linux Mint 27.

## How it works

GRUB's own script, `/etc/grub.d/10_linux`, writes the menu entries. The installer adds `10_linuxmint`, which runs that script and changes only the names. New kernels appear and boot as usual.

`10_linux` is set to not run by itself, so you don't get both names. If a GRUB update turns it back on, you'll see "Ubuntu" and "Linux Mint" side by side, and both work. Run the installer again to fix it.

## Don't change `GRUB_DISTRIBUTOR`

This is the usual advice online, but Mint sets it to "Ubuntu" on purpose. GRUB's installer also uses it to choose the startup folder on the EFI partition, and Secure Boot's files expect that folder to be `ubuntu`, so changing it can stop the PC from starting.

Don't copy the entry in Grub Customizer either. It writes one kernel version into the copy, so new kernels install but never start.
