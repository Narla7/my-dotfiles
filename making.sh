#!/usr/bin/env bash
# making.sh — full-disk installer for Reckoner OS.
#
# Runs from the Arch live ISO (or the Reckoner ISO). It erases one disk,
# installs a minimal Arch system, then runs the Reckoner dotfiles installer
# inside the target chroot. Everything finishes before the reboot, so the
# first boot goes straight to ly -> Hyprland -> Quickshell.
#
# Usage:
#   ./making.sh              interactive install
#   ./making.sh --dry-run    ask the questions, print the plan, change nothing
#   ./making.sh --help
#
# Environment overrides (testing / unattended):
#   RECKONER_REPO   git URL to clone (default below)
#   RECKONER_SRC    existing checkout to use instead of cloning
#   RECKONER_DISK   disk to install to, skipping the disk menu

set -euo pipefail

REPO_URL="${RECKONER_REPO:-https://github.com/Narla7/Reckoner-Shell.git}"
TARGET=/mnt
LOG=/tmp/reckoner-install.log
DRY_RUN=0

case "${1:-}" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
        sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'
        exit 0
        ;;
    "") ;;
    *) echo "unknown option: $1 (try --help)" >&2; exit 2 ;;
esac

exec > >(tee -a "$LOG") 2>&1
trap 'rc=$?; printf "\nmaking.sh failed at line %s — see %s\n" "$LINENO" "$LOG" >&2; exit "$rc"' ERR

BOLD=$'\033[1m' RST=$'\033[0m' RED=$'\033[31m' YLW=$'\033[33m'
say()  { printf '%s\n' "$*"; }
step() { printf '\n%s── %s%s\n' "$BOLD" "$*" "$RST"; }
warn() { printf '%swarning:%s %s\n' "$YLW" "$RST" "$*" >&2; }
die()  { printf '%serror:%s %s\n' "$RED" "$RST" "$*" >&2; exit 1; }

WORK=""
cleanup() { [[ -n $WORK ]] && rm -rf "$WORK"; }
trap cleanup EXIT

# ────────────────────────────────────────────────────────────────── preflight
step "preflight"

if (( ! DRY_RUN )); then
    [[ $EUID -eq 0 ]] || die "run this as root (the live ISO already is)"
    [[ -d /sys/firmware/efi ]] || die "UEFI only — no BIOS support"
    for c in pacstrap sgdisk mkfs.fat mkfs.ext4 arch-chroot genfstab blkid \
             udevadm partprobe lsblk findmnt; do
        command -v "$c" >/dev/null 2>&1 || die "missing '$c' — boot the Arch ISO"
    done
    # QEMU user networking cannot ping; use an HTTP probe when curl exists.
    if command -v curl >/dev/null 2>&1; then
        curl -fsI --max-time 10 https://archlinux.org/ >/dev/null 2>&1 ||
            die "no network — connect first"
    else
        ping -c1 -W3 archlinux.org >/dev/null 2>&1 || die "no network — connect first"
    fi
else
    for c in lsblk findmnt; do
        command -v "$c" >/dev/null 2>&1 || die "missing '$c'"
    done
fi

if ! command -v git >/dev/null 2>&1; then
    (( DRY_RUN )) && die "git is required (even for --dry-run)"
    say "installing git on the live medium"
    pacman -Sy --noconfirm --needed git
fi

# ─────────────────────────────────────────────────────────────── fetch source
step "fetching Reckoner"

SRC="${RECKONER_SRC:-}"
if [[ -z $SRC ]]; then
    WORK=$(mktemp -d)
    git clone --depth 1 "$REPO_URL" "$WORK/reckoner"
    SRC="$WORK/reckoner"
fi
[[ -f $SRC/packages/system.packages ]] ||
    die "$SRC is not a Reckoner checkout (packages/system.packages missing)"
[[ -f $SRC/install.sh ]] || die "$SRC/install.sh is missing"

# ──────────────────────────────────────────────────────────────────── answers
step "answers"

live_disk() {
    local src parent
    src=$(findmnt -n -o SOURCE /run/archiso/bootmnt 2>/dev/null) ||
        src=$(findmnt -n -o SOURCE / 2>/dev/null) || return 0
    src=${src%%\[*}
    while [[ -n $src ]]; do
        parent=$(lsblk -dno PKNAME "$src" 2>/dev/null) || break
        [[ -n $parent ]] || break
        src="/dev/$parent"
    done
    printf '%s\n' "$src"
}

LIVE=$(live_disk)

if [[ -n ${RECKONER_DISK:-} ]]; then
    DISK=$RECKONER_DISK
    [[ -b $DISK ]] || die "$DISK is not a block device"
    (( DRY_RUN )) || [[ $DISK != "$LIVE" ]] || die "$DISK is the live medium"
else
    mapfile -t DISKS < <(
        lsblk -dpno NAME | while read -r d; do
            [[ $(lsblk -dno TYPE "$d" 2>/dev/null) == disk ]] || continue
            [[ $d == /dev/zram* || $d == /dev/loop* || $d == /dev/ram* ]] && continue
            [[ $d == "$LIVE" ]] && continue
            [[ -n $(lsblk -dno SIZE "$d" 2>/dev/null) ]] || continue
            printf '%s\n' "$d"
        done
    )
    (( ${#DISKS[@]} )) || die "no installable disks found"

    for i in "${!DISKS[@]}"; do
        d=${DISKS[i]}
        printf '  [%d] %-14s %8s  %s\n' "$((i + 1))" "$d" \
            "$(lsblk -dno SIZE "$d")" "$(lsblk -dno MODEL "$d" | sed 's/^ *//')"
    done

    while true; do
        read -rp "Disk number [1-${#DISKS[@]}]: " choice
        if [[ $choice =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#DISKS[@]} )); then
            break
        fi
        warn "enter a number between 1 and ${#DISKS[@]}"
    done
    DISK=${DISKS[$((choice - 1))]}
fi

if (( ! DRY_RUN )) && [[ -n $(lsblk -no MOUNTPOINT "$DISK" | tr -d '[:space:]') ]]; then
    die "$DISK has mounted partitions — unmount them first"
fi

while true; do
    read -rp "Username: " USERNAME
    if [[ ! $USERNAME =~ ^[a-z_][a-z0-9_-]*$ ]] || (( ${#USERNAME} > 32 )); then
        warn "lowercase letters, digits, _ and -; start with a letter or _; max 32"
        continue
    fi
    case "$USERNAME" in
        root|bin|daemon|mail|ftp|http|nobody|dbus|git|ly|adm|lp|sync|shutdown|halt|operator)
            warn "'$USERNAME' is a reserved system account"
            ;;
        systemd-*)
            warn "'$USERNAME' is a reserved system account"
            ;;
        *) break ;;
    esac
done

while true; do
    read -rp "Hostname: " NEW_HOST
    if [[ $NEW_HOST =~ ^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?$ ]]; then
        break
    fi
    warn "letters, digits and dashes; no leading or trailing dash"
done

while true; do
    read -rsp "Password for $USERNAME: " PASSWORD; echo
    read -rsp "Confirm password: " PASSWORD2; echo
    if [[ -n $PASSWORD && $PASSWORD == "$PASSWORD2" ]]; then
        break
    fi
    warn "passwords are empty or do not match"
done

read -rp "Timezone [UTC]: " NEW_TZ
NEW_TZ=${NEW_TZ:-UTC}
[[ $NEW_TZ != *..* && $NEW_TZ =~ ^[A-Za-z0-9/_+-]+$ ]] || die "invalid timezone: $NEW_TZ"
[[ -f /usr/share/zoneinfo/$NEW_TZ ]] || die "unknown timezone: $NEW_TZ"

# ──────────────────────────────────────────────────────────────────── summary
step "summary"
cat <<EOF
  Disk:      $DISK  ($(lsblk -dno SIZE,MODEL "$DISK" | sed 's/  */ /g'))
  Firmware:  UEFI, systemd-boot
  Layout:    2 GiB FAT32 ESP (/boot) + ext4 root (/)
  Hostname:  $NEW_HOST
  User:      $USERNAME  (wheel, fish)
  Timezone:  $NEW_TZ
  Desktop:   $SRC, installed by install.sh
  WARNING:   every partition and file on $DISK will be destroyed.
EOF

if (( DRY_RUN )); then
    say ""
    say "dry run — nothing was changed"
    exit 0
fi

read -rp "Type 'yes' to erase $DISK: " answer
[[ $answer == yes ]] || die "aborted"

# ────────────────────────────────────────────────────────────────────── disk
step "partitioning $DISK"

umount -R "$TARGET" 2>/dev/null || true
wipefs -af "$DISK"
sgdisk --zap-all "$DISK"
sgdisk -n 1:1MiB:+2GiB -t 1:ef00 -c 1:RECKONER_EFI \
       -n 2:0:0      -t 2:8300 -c 2:RECKONER "$DISK"
partprobe "$DISK" 2>/dev/null || true
udevadm settle

if [[ $DISK =~ [0-9]$ ]]; then
    ESP="${DISK}p1" ROOT="${DISK}p2"
else
    ESP="${DISK}1" ROOT="${DISK}2"
fi
[[ -b $ESP && -b $ROOT ]] || die "partitions did not appear on $DISK"

# FAT labels are limited to 11 characters.
mkfs.fat -F32 -n RECKONERESP "$ESP"
mkfs.ext4 -F -L RECKONER "$ROOT"

mkdir -p "$TARGET"
mount "$ROOT" "$TARGET"
# /boot must be created inside the freshly mounted root, not before it.
mkdir -p "$TARGET/boot"
mount "$ESP" "$TARGET/boot"

# ───────────────────────────────────────────────────────────────────── base
step "installing Arch base"

mapfile -t PKGS < <(sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^$/d' \
    "$SRC/packages/system.packages")
(( ${#PKGS[@]} )) || die "packages/system.packages is empty"
pacstrap -K "$TARGET" "${PKGS[@]}"
genfstab -U "$TARGET" >> "$TARGET/etc/fstab"

# ─────────────────────────────────────────────────────────────────── system
step "configuring system"

cat > "$TARGET/root/reckoner-chroot.sh" <<'CHROOT'
#!/bin/bash
set -euo pipefail

ln -sf "/usr/share/zoneinfo/$R_TZ" /etc/localtime
hwclock --systohc 2>/dev/null || true

printf 'en_US.UTF-8 UTF-8\n' > /etc/locale.gen
locale-gen
printf 'LANG=en_US.UTF-8\n' > /etc/locale.conf
printf 'KEYMAP=us\n' > /etc/vconsole.conf

printf '%s\n' "$R_HOST" > /etc/hostname
cat > /etc/hosts <<HOSTS
127.0.0.1 localhost
::1 localhost
127.0.1.1 $R_HOST.localdomain $R_HOST
HOSTS

if ! id -u "$R_USER" >/dev/null 2>&1; then
    # bash for now: fish is installed by install.sh later, and su - needs a
    # shell that already exists.
    useradd -m -G wheel -s /bin/bash "$R_USER"
fi

install -d -m 755 /etc/sudoers.d
printf '%%wheel ALL=(ALL:ALL) ALL\n' > /etc/sudoers.d/10-wheel
chmod 0440 /etc/sudoers.d/10-wheel
visudo -cf /etc/sudoers.d/10-wheel >/dev/null

# System-wide so the prompt works on first login without a user fish config.
install -d -m 755 /etc/fish/conf.d
printf 'starship init fish | source\n' > /etc/fish/conf.d/starship.fish

systemctl enable NetworkManager.service
systemctl enable ly.service
mkinitcpio -P
CHROOT
chmod +x "$TARGET/root/reckoner-chroot.sh"
arch-chroot "$TARGET" env R_TZ="$NEW_TZ" R_HOST="$NEW_HOST" R_USER="$USERNAME" \
    /bin/bash /root/reckoner-chroot.sh
rm -f "$TARGET/root/reckoner-chroot.sh"

printf '%s:%s\n' "$USERNAME" "$PASSWORD" | arch-chroot "$TARGET" chpasswd
unset PASSWORD PASSWORD2

# ────────────────────────────────────────────────────────────────── desktop
step "installing Reckoner desktop"

mkdir -p "$TARGET/home/$USERNAME/reckoner"
cp -a "$SRC/." "$TARGET/home/$USERNAME/reckoner/"

USER_ID=$(arch-chroot "$TARGET" id -u "$USERNAME")
GROUP_ID=$(arch-chroot "$TARGET" id -g "$USERNAME")
chown -R "$USER_ID:$GROUP_ID" "$TARGET/home/$USERNAME"

say "install.sh will now ask for $USERNAME's sudo password"
arch-chroot "$TARGET" su - "$USERNAME" -c "cd ~/reckoner && ./install.sh"

# install.sh installed fish; make it the login shell now that it exists.
arch-chroot "$TARGET" chsh -s /usr/bin/fish "$USERNAME"

# ───────────────────────────────────────────────────────────────────── boot
step "installing systemd-boot"

ROOT_UUID=$(blkid -s UUID -o value "$ROOT")
[[ -n $ROOT_UUID ]] || die "could not read the root filesystem UUID"

arch-chroot "$TARGET" bootctl --esp-path=/boot install
mkdir -p "$TARGET/boot/loader/entries"
cat > "$TARGET/boot/loader/loader.conf" <<EOF
default reckoner.conf
timeout 3
console-mode max
EOF
cat > "$TARGET/boot/loader/entries/reckoner.conf" <<EOF
title Reckoner OS
linux /vmlinuz-linux
initrd /initramfs-linux.img
options root=UUID=$ROOT_UUID rw
EOF

# ─────────────────────────────────────────────────────────────────── verify
step "verify"

arch-chroot "$TARGET" pacman -Q base linux sudo networkmanager ly \
    hyprland quickshell fish >/dev/null
arch-chroot "$TARGET" id "$USERNAME" >/dev/null
arch-chroot "$TARGET" passwd -S "$USERNAME" | grep -qE '^[^ ]+ P'
arch-chroot "$TARGET" visudo -cf /etc/sudoers.d/10-wheel >/dev/null
[[ $(arch-chroot "$TARGET" systemctl is-enabled ly.service) == enabled ]] ||
    die "ly.service is not enabled"
[[ -f $TARGET/usr/share/wayland-sessions/hyprland.desktop ]] ||
    die "hyprland.desktop is missing — ly has no session"
[[ -f $TARGET/boot/loader/entries/reckoner.conf ]] ||
    die "systemd-boot entry is missing"
[[ $(arch-chroot "$TARGET" getent passwd "$USERNAME" | cut -d: -f7) == /usr/bin/fish ]] ||
    die "$USERNAME's login shell is not fish"
[[ -L $TARGET/etc/localtime ]] || die "/etc/localtime is not set"
[[ -f $TARGET/etc/fish/conf.d/starship.fish ]] ||
    die "system-wide starship activation for fish is missing"

# ──────────────────────────────────────────────────────────────────── finish
step "done"

# The live /tmp log disappears on reboot; keep a copy on the installed system.
install -D -m 644 "$LOG" "$TARGET/var/log/reckoner-install.log"

sync
umount -R "$TARGET"

say "Reckoner OS is installed on $DISK."
say "Log in at ly as $USERNAME; Hyprland and Quickshell start automatically."
say "Install log on the installed system: /var/log/reckoner-install.log"
say ""
read -rp "Reboot now? [y/N] " reboot_now
if [[ $reboot_now =~ ^[Yy]$ ]]; then
    reboot
fi
