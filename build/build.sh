#!/usr/bin/env bash
# Runs inside the image build (see Dockerfile). /ctx = ./build from the repo.
set -euxo pipefail

CTX=/ctx

# --- Static files (kargs, repo files, user service, helper script) ---
cp -rv "$CTX/files/." /
chmod 0755 /usr/bin/setup-user-env

# --- Repositories ---
rpm --import https://packages.microsoft.com/keys/microsoft.asc
curl -fsSL https://download.docker.com/linux/fedora/docker-ce.repo \
    -o /etc/yum.repos.d/docker-ce.repo

# --- Packages ---
dnf install -y \
    code \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin \
    docker-ce-rootless-extras \
    fuse-overlayfs \
    slirp4netns \
    chromium \
    typst \
    zsh \
    zsh-autosuggestions \
    zsh-syntax-highlighting \
    util-linux-user
dnf clean all

# Rootless Docker only: keep the system daemon off
systemctl disable docker.service docker.socket || true

# New users get zsh as login shell
sed -i 's|^SHELL=.*|SHELL=/usr/bin/zsh|' /etc/default/useradd

# --- Zsh config ---
cat "$CTX/zshrc.append" >> /etc/zshrc

# --- One-time per-user setup (rootless Docker) ---
systemctl --global enable setup-user-env.service
