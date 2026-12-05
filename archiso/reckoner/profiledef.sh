#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="reckoner"
iso_label="RECKONER_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="Reckoner OS <https://github.com/Narla7/Reckoner-Shell>"
iso_application="Reckoner OS Live/Installer (alpha)"
iso_version="0.1.0-alpha"
install_dir="arch"
bootmodes=('uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86,arm64' '-b' '1M' '-Xdict-size' '1M')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')
kernel_params_aarch64="clk_ignore_unused pd_ignore_unused arm64.nopauth"
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/root/.automated_script.sh"]="0:0:755"
  ["/root/.gnupg"]="0:0:700"
  ["/usr/local/bin/choose-mirror"]="0:0:755"
  ["/usr/local/bin/Installation_guide"]="0:0:755"
  ["/usr/local/bin/livecd-sound"]="0:0:755"
  ["/usr/local/bin/reckoner-install"]="0:0:755"
  ["/usr/local/share/reckoner/making.sh"]="0:0:755"
  ["/usr/local/share/reckoner/install.sh"]="0:0:755"
  ["/usr/local/share/reckoner/sync.sh"]="0:0:755"
)
