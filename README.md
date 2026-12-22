# Dotfiles

Personal configuration files, managed with GNU Stow. Split into modules to switch between X11 and Wayland while keeping common configs separate.

## Prerequisites

```bash
sudo pacman -S --needed git stow base-devel
git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
cd /tmp/yay-bin && makepkg -si
```

## Installation

```bash
git clone https://github.com/repen7ant/dotfiles ~/dotfiles
cd ~/dotfiles
```

## Applying Configurations

### Common (Bash, Neovim, Kitty, Starship, Yazi, etc.)

```bash
cd ~/dotfiles/common
stow -t ~ *
```

### Graphical Environment

**Wayland (Niri, Quickshell, Fuzzel):**

`wayland` is a single stow package, so it is applied from the repo root:

```bash
cd ~/dotfiles
stow -t ~ wayland
```

Dark theme for the browser and GTK apps (stored in dconf, not in files):

```bash
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
```

**X11 (i3, Polybar, Rofi, Picom, etc.):**

```bash
cd ~/dotfiles/xorg
stow -t ~ *
```

### System (VPN toggle)

Root-owned copies, so the bar can switch VPN without a password:

```bash
cd ~/dotfiles/system
sudo install -m755 vpn-toggle /usr/local/bin/vpn-toggle
sudo visudo -cf vpn-toggle.sudoers && sudo install -m440 vpn-toggle.sudoers /etc/sudoers.d/vpn-toggle
```

### System (bypass v2rayA)

`novpn <command>` runs a program outside v2rayA (Steam launch options: `novpn %command%`):

```bash
cd ~/dotfiles/system
sudo groupadd -f novpn && sudo gpasswd -a $USER novpn
sudo install -m755 novpn /usr/local/bin/novpn
sudo install -Dm2755 -o root -g novpn /usr/bin/setpriv /usr/local/lib/novpn/setpriv
sudo install -Dm644 novpn.nft /etc/nftables.d/novpn.nft
sudo install -m644 novpn.service /etc/systemd/system/novpn.service
sudo systemctl enable --now novpn
```

### System (niri cursor fix)

Patched niri, so OBS doesn't keep a stale cursor on stream (e.g. after closing the inventory in a game):

```bash
cd ~/dotfiles/system/niri-cursor-fix
makepkg -si
```

`pacman -Syu` replaces it with the unpatched niri when Arch updates it. To rebuild for the new version, set `pkgver` in `PKGBUILD`, then:

```bash
sudo pacman -S --needed pacman-contrib
cd ~/dotfiles/system/niri-cursor-fix
updpkgsums
makepkg -si
```

## Troubleshooting

**Conflict error** — target already exists:

```bash
rm -rf ~/.config/nvim
cd ~/dotfiles/common
stow -t ~ nvim
```

**Remove symlinks:**

```bash
cd ~/dotfiles/common   # or xorg
stow -t ~ -D *

cd ~/dotfiles
stow -t ~ -D wayland
```

## Packages

```bash
yay -S --needed discord dbeaver gimp github-desktop-bin helium-browser-bin libreoffice-still feishin prismlauncher qbittorrent telegram-desktop torbrowser-launcher virt-manager v2raya waypaper picard gpu-screen-recorder-ui fuzzel 7zip btop cmatrix cuetools fastfetch fd fzf less mpv mpv-uosc-git neovim nmap ripgrep rsync shntool speedtest-cli tree unzip wget wl-clipboard yazi zip zoxide eza openssh tailscale gpu-screen-recorder stow starship cmake composer docker docker-buildx docker-compose go jdk17-openjdk jdk21-openjdk kitty npm python-uv ruff git tree-sitter-cli niri xwayland-satellite xdg-desktop-portal-gnome gnome-keyring playerctl swaybg wlsunset quickshell upower power-profiles-daemon mpd libvirt qemu-full ly pavucontrol pipewire-pulse wireplumber rtkit networkmanager amneziawg-tools amneziawg-go openresolv dnsmasq openbsd-netcat ttf-jetbrains-mono-nerd noto-fonts-cjk noto-fonts-emoji bibata-cursor-theme-bin
```
