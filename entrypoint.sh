#!/bin/bash
set -e

sudo chown -R jumpuser:jumpuser /home/jumpuser -R

echo "=== Starting Jumphost ==="
mkdir -p /var/run/sshd

if [ -d /home/jumpuser/.ssh ]; then
  chown -R jumpuser:jumpuser /home/jumpuser/.ssh 2>/dev/null || true
fi

echo "Testing SSH configuration..."
/usr/sbin/sshd -t
if [ $? -ne 0 ]; then
  echo "ERROR: SSH config is invalid!"
  exit 1
fi

echo "SSH config OK - Starting SSH server..."
/usr/sbin/sshd
# exec /usr/sbin/sshd -D -e

# START D-BUS
echo "Starting D-Bus..."
mkdir -p /run/dbus
rm -f /run/dbus/pid
dbus-daemon --system --fork

# CREATE XDG_RUNTIME_DIR for jumpuser
echo "Setting up runtime directory..."
JUMPUSER_UID=$(id -u jumpuser)
mkdir -p /run/user/${JUMPUSER_UID}
chown jumpuser:jumpuser /run/user/${JUMPUSER_UID}
chmod 700 /run/user/${JUMPUSER_UID}

echo "Creating xrdp startwm.sh..."
cat >/etc/xrdp/startwm.sh <<'EOF'
#!/bin/sh

# Set up XDG runtime directory
export XDG_RUNTIME_DIR=/run/user/$(id -u)
if [ ! -d "$XDG_RUNTIME_DIR" ]; then
    mkdir -p $XDG_RUNTIME_DIR
    chmod 700 $XDG_RUNTIME_DIR
fi

# Set session type
export XDG_SESSION_TYPE=x11
export XDG_CURRENT_DESKTOP=KDE

# Start D-Bus session
eval $(dbus-launch --sh-syntax)

# Start KDE Plasma
exec startplasma-x11
EOF
chmod +x /etc/xrdp/startwm.sh

echo "Starting RDP server..."
service xrdp start

# Keep container running
exec tail -f /var/log/xrdp.log
