FROM quay.io/almalinuxorg/almalinux-bootc:10.3.20261219.0

# Intentionally in /usr to reach deployed system 
# make sshd look in username.keys
RUN mkdir -p /usr/ssh && \
    echo "AuthorizedKeysFile /usr/ssh/%u.keys .ssh/authorized_keys" > /etc/ssh/sshd_config.d/30-auth-system.conf && \
    echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL3PJej4Ol8pD5IpvRL80bs6pjh/ucGYvZMSbByfFPfH temp" > /usr/ssh/root.keys && \
    chmod 0600 /usr/ssh/root.keys
    
RUN bootc container lint
