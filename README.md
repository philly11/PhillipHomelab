# Homelab

Ansible configuration for my home server (Debian 13 on a Lenovo Yoga 900),
running Docker, Caddy, AdGuard Home, Uptime Kuma, Prometheus and Grafana,
with Tailscale for remote access and restic backups to Backblaze B2.

## Usage

    ansible all -m ping
    ansible-playbook base.yml --check --diff -K
    ansible-playbook base.yml -K
