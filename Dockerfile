FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Europe/Brussels

# Install everything needed
RUN apt-get update && apt-get install -y \
    openssh-server \
    kde-plasma-desktop \
    konsole \
    dolphin \
    kate \
    chromium \
    sudo \
    xauth \
    btop wget curl jq xq git \
    xauth \
    xrdp \
    xorgxrdp \
    dbus-x11 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create a normal user with sudo
RUN useradd -m -s /bin/bash -G sudo jumpuser && \
    echo "jumpuser ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# SSH config for X11 forwarding
RUN mkdir -p /etc/ssh/sshd_config.d && \
    echo "X11Forwarding yes" > /etc/ssh/sshd_config.d/jumphost.conf && \
    echo "X11UseLocalhost no" >> /etc/ssh/sshd_config.d/jumphost.conf && \
    echo "PasswordAuthentication no" >> /etc/ssh/sshd_config.d/jumphost.conf && \
    echo "PubkeyAuthentication yes" >> /etc/ssh/sshd_config.d/jumphost.conf

RUN ssh-keygen -A

# Setup SSH for jumpuser
RUN mkdir -p /home/jumpuser/.ssh && \
    chmod 700 /home/jumpuser/.ssh && \
    chown jumpuser:jumpuser /home/jumpuser/.ssh

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Configure xrdp for KDE
# RUN echo "startplasma-x11" > /etc/skel/.xsession && \
#     cp /etc/skel/.xsession /home/jumpuser/.xsession && \
#     chown jumpuser:jumpuser /home/jumpuser/.xsession && \
#     chmod +x /home/jumpuser/.xsession

# RUN sed -i 's/^test -x \/etc\/X11\/Xsession/# test -x \/etc\/X11\/Xsession/' /etc/xrdp/startwm.sh && \
#     echo "unset DBUS_SESSION_BUS_ADDRESS" >> /etc/xrdp/startwm.sh && \
#     echo "unset XDG_RUNTIME_DIR" >> /etc/xrdp/startwm.sh && \
#     echo "export XDG_CURRENT_DESKTOP=KDE" >> /etc/xrdp/startwm.sh && \
#     echo "export XDG_SESSION_TYPE=x11" >> /etc/xrdp/startwm.sh && \
#     echo "exec startplasma-x11" >> /etc/xrdp/startwm.sh



EXPOSE 22 3389

ENTRYPOINT ["/entrypoint.sh"]
