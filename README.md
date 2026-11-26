# Dotfiles

Automated Arch Linux workstation setup powered by Chezmoi and modular Ansible roles.

## Bootstrap (after Phase 1 OS install)

```bash
sudo pacman -Syu --needed --noconfirm chezmoi
chezmoi init --apply allanweibel
```
