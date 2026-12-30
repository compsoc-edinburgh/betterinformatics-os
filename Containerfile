FROM quay.io/almalinuxorg/almalinux-bootc:10.3.20261219.0

# Basic better shell
RUN dnf install -y zsh

# Add all config files to the image
COPY usr/ /usr/

# Intentionally in /usr to reach deployed system 
# make sshd look in username.keys
RUN mkdir -p /usr/ssh && \
    echo "AuthorizedKeysFile /usr/ssh/%u.keys .ssh/authorized_keys" > /etc/ssh/sshd_config.d/30-auth-system.conf && \
    echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL3PJej4Ol8pD5IpvRL80bs6pjh/ucGYvZMSbByfFPfH temp" > /usr/ssh/root.keys && \
    chmod 0600 /usr/ssh/root.keys

# Login Passwords
RUN usermod -p '$6$SpAvSkPoXXRhoHSk$Et8Ic7qH/m34rRUG0dPEaI8btBYjwz.2KHhrlsV3Ppo8RBo9aiOWAcfdSUyNPLou89fozfYRURqX/xPaf1Swn.' root
RUN useradd -m -s /bin/zsh -G wheel compsoc && \
    usermod -p '$6$yKLop1kidMPo1Azk$ZJwLhP598cXiHP4d3NQDoSeZqAFg0Ut/H39TG71eV7oastLj5zNQtD4OS9qfua9fDKcRDeza0WPqeaula9vVx/' compsoc

# Set up k3s - https://docs.k3s.io/installation/requirements
RUN dnf install -y kernel-modules-extra container-selinux https://github.com/k3s-io/k3s-selinux/releases/download/v1.7.testing.5/k3s-selinux-1.7-5.el10.noarch.rpm
RUN curl -sfL https://get.k3s.io | \
        # Use /usr instead of /etc for bootc
        K3S_CONFIG_FILE="/usr/lib/rancher/k3s/config.yaml" \
        # Use /usr/bin instead of /usr/local/bin default
        INSTALL_K3S_BIN_DIR=/usr/bin \
        # Skip SELinux check since build time has no SELinux
        # (Manually needs k3s-selinux installed beforehand)
        INSTALL_K3S_SKIP_SELINUX_RPM=true \
        # Skip systemd daemon reload since build time has no systemd
        INSTALL_K3S_SKIP_ENABLE=true \
        sh -s - \
        # Manually set unit to run on boot
        && systemctl enable k3s

# Basic utilities (need EPEL for rg and fd)
RUN dnf install -y epel-release && dnf config-manager --set-enabled crb
RUN dnf install -y vim git ripgrep fd-find

# Disable countme, since EPEL's repo (specifically, since it's the only one that
# is not made for AlmaLinux) file uses a $stream template variable that doesn't
# exist on AlmaLinux but does on Fedora by default
RUN systemctl mask --now rpm-ostree-countme.timer

RUN dnf clean all && rm -rf /var/cache/dnf

RUN bootc container lint
