FROM quay.io/almalinuxorg/almalinux-bootc:10.3.20261219.0

# Basic better shell
RUN dnf install -y zsh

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
RUN dnf install -y kernel-modules-extra
RUN curl -sfL https://get.k3s.io | K3S_CONFIG_FILE="/usr/lib/rancher/k3s/config.yaml"  sh -s -

RUN bootc container lint
