# Void Linux Base ISO Installation Guide (`void-installer`)

A step-by-step guide to downloading, installing, configuring, and booting **Void Linux** using the official `void-installer` TUI (Text User Interface), following the [Void Linux Handbook](https://docs.voidlinux.org/installation/live-images/guide.html).

> **Note:** This guide assumes a modern **UEFI** system and uses the **glibc** base live image. `void-installer` handles standard partitioning, `fstab`, user creation, and GRUB automatically. (If you need LVM, LUKS encryption, or ZFS, use a manual `chroot` installation instead.)

## Prerequisites

* A USB flash drive (at least 2 GB).

* A working internet connection (optional if you choose **Local** installation, recommended for **Network** installation).

* Backup any important data on your target drive, as partitioning will erase it.

## 1. Download the Base ISO & Verify

1. Visit the official Void Linux download page: <https://voidlinux.org/download/>

2. Choose your architecture (typically **x86_64**).

3. Select the **glibc** version (recommended for broad software compatibility) and download the **base** live image (e.g., `void-live-x86_64-YYYYMMDD-base.iso`).

4. Download `sha256sum.txt` from the same directory and verify the ISO integrity:

```bash
sha256sum -c --ignore-missing sha256sum.txt
```

## 2. Create a Bootable USB Drive

Identify your USB drive with `lsblk` (e.g., `/dev/sdX` — double-check carefully so you do not overwrite your main drive):

```bash
lsblk
```

Flash the ISO to the USB drive using `dd` (replace `/dev/sdX` with your actual USB device, **not** a partition like `sdX1`):

```bash
sudo dd if=void-live-x86_64-*.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

## 3. Boot into the Live Environment

1. Insert the USB drive and reboot your computer.

2. Open your BIOS/UEFI boot menu (common keys: `F2`, `F10`, `F12`, `Del`, or `Esc`).

3. Ensure **Secure Boot** is disabled and select your USB drive in **UEFI mode**.

4. Select the first option in the boot menu to boot Void Linux.

5. Log in with the default live credentials:

   * **Username:** `root`

   * **Password:** `voidlinux`

*(Optional)* If you need a non-US keyboard before starting the installer:

```bash
loadkeys <layout>   # e.g., loadkeys us, loadkeys uk, loadkeys de
```

## 4. Launch `void-installer`

Start the guided installer:

```bash
void-installer
```

Read the welcome screen and press `Enter` to open the main menu. You will walk through each option in order using the arrow keys, `Enter`, and `Tab`.

## 5. Walk Through the `void-installer` Menu

### Keyboard

Select your system keyboard layout (e.g., `us`).

### Network

* Choose your network interface (Ethernet or Wi-Fi).

* **Ethernet:** Usually configures automatically via DHCP.

* **Wi-Fi:** Select your wireless interface, enter your SSID and password, and verify the connection.

### Source

Choose where packages will be installed from:

* **Local** *(Recommended if offline)*: Installs the packages bundled on the live ISO.

* **Network**: Downloads the latest base packages from Void's repositories (requires a working internet connection).

### Hostname

Enter a name for your computer (e.g., `voidbox`).

### Locale *(glibc only)*

Select your system locale (e.g., `en_US.UTF-8`).

### Timezone

Select your region and city (e.g., `Asia/Amman`).

### RootPassword

Enter and confirm a password for the `root` account.

### UserAccount

1. Enter a login username (e.g., `alice`).

2. Enter a display/description name.

3. Enter and confirm the user's password.

4. Keep the default group memberships (or confirm `wheel` is included so your user can run `sudo`).

### BootLoader

* Select the disk where GRUB will be installed (e.g., `/dev/nvme0n1` or `/dev/sda` — **the whole disk**, not a partition).

* When asked whether to use a graphical terminal for GRUB, choose `Yes` (default) or `No`.

### Partition

1. Select your target installation disk (e.g., `/dev/nvme0n1` or `/dev/sda`).

2. Choose `cfdisk` as the partitioning tool.

3. If prompted for a label type, select **`gpt`**.

4. Create the recommended UEFI layout:

| Partition | Size | Type | Purpose | 
| ----- | ----- | ----- | ----- | 
| **1** | `512M` (or `1G`) | `EFI System` | EFI Bootloader (`/boot/efi`) | 
| **2** | RAM size (optional, e.g., `4G`) | `Linux swap` | Swap space | 
| **3** | Remaining space | `Linux filesystem` | Root (`/`) | 

5. Select **Write**, type `yes`, and then **Quit**.

### Filesystems

Assign a filesystem type and mount point to each partition you just created:

1. **EFI partition** (e.g., `/dev/nvme0n1p1` or `/dev/sda1`):

   * Filesystem: **`vfat`**

   * Mount point: **`/boot/efi`**

   * Create filesystem: **`Yes`**

2. **Swap partition** (if created, e.g., `/dev/nvme0n1p2` or `/dev/sda2`):

   * Filesystem: **`swap`**

   * Create filesystem: **`Yes`**

3. **Root partition** (e.g., `/dev/nvme0n1p3` or `/dev/sda3`):

   * Filesystem: **`ext4`** (or `xfs`/`btrfs`)

   * Mount point: **`/`**

   * Create filesystem: **`Yes`**

4. Select **Done** when finished.

### Settings *(Optional Review)*

Select **Settings** to double-check your hostname, locale, user, bootloader disk, and partition layout before writing changes.

## 6. Install and Reboot

1. Select **Install** from the main menu and confirm **`Yes`** to begin formatting and installing Void Linux.

2. Wait for the installer to copy packages, generate the initramfs, configure `fstab`, and install GRUB.

3. When prompted **"Do you want to reboot the system?"**, select **`Yes`**.

4. **Remove the USB flash drive** as the computer restarts.

## 7. First Login & Post-Install Setup

1. After rebooting, you will see the GRUB menu with **Void GNU/Linux**. Press `Enter` to boot.

2. At the TTY login prompt, log in with the **username** and **password** you created in the `UserAccount` step.

3. Sync the repositories and update `xbps` itself first:

```bash
sudo xbps-install -Su xbps
```

4. Update the rest of the system to the latest packages:

```bash
sudo xbps-install -Su
```

5. Install `git`:

```bash
sudo xbps-install -S git
```

6. Clone the `setup-void-linux` repository:

```bash
git clone https://github.com/malek-murad/setup-void-linux.git
```

7. Enter the repository directory, make `setup.sh` executable, and run it:

```bash
cd setup-void-linux
chmod +x setup.sh
./setup.sh
```

8. Reboot the system to apply all changes:

```bash
sudo reboot
```

You now have a clean, updated, and customized Void Linux installation ready to use!
