FROM amazonlinux:2023

LABEL maintainer='David GUENAULT'

ENV container=docker

RUN INSTALL_PKGS='findutils initscripts iproute python3 sudo openssh-server' \
    && dnf makecache && dnf install -y $INSTALL_PKGS \
    && dnf clean all

# Créer un utilisateur non-root
RUN useradd -m -s /bin/bash ec2-user && \
    echo 'ec2-user:amazonlinux' | chpasswd && \
    usermod -aG wheel ec2-user

# Copier et configurer la clé SSH publique
COPY id_rsa.pub /tmp/id_rsa.pub

# Configurer les authorized_keys pour root et ec2-user
RUN mkdir -p /root/.ssh && \
    cat /tmp/id_rsa.pub >> /root/.ssh/authorized_keys && \
    chmod 700 /root/.ssh && \
    chmod 600 /root/.ssh/authorized_keys && \
    mkdir -p /home/ec2-user/.ssh && \
    cat /tmp/id_rsa.pub >> /home/ec2-user/.ssh/authorized_keys && \
    chmod 700 /home/ec2-user/.ssh && \
    chmod 600 /home/ec2-user/.ssh/authorized_keys && \
    chown -R ec2-user:ec2-user /home/ec2-user/.ssh && \
    rm /tmp/id_rsa.pub

RUN find /etc/systemd/system \
    /lib/systemd/system \
    -path '*.wants/*' \
    -not -name '*journald*' \
    -not -name '*systemd-tmpfiles*' \
    -not -name '*systemd-user-sessions*' \
    -print0 | xargs -0 rm -vf

# add ec2 user to sudo without password
RUN echo 'ec2-user ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/ec2-user && \
    chmod 0440 /etc/sudoers.d/ec2-user    

# Générer les clés d'hôte SSH
RUN ssh-keygen -A

# Configurer SSH
RUN sed -i 's/#PermitRootLogin yes/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PubkeyAuthentication yes/PubkeyAuthentication yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# Activer SSH
RUN systemctl enable sshd



VOLUME [ "/sys/fs/cgroup" ]

ENTRYPOINT [ "/usr/sbin/init" ]
