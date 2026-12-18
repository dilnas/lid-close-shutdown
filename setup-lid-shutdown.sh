#!/bin/bash
set -e

echo "== Installing acpid =="
apt-get update -qq
apt-get install -y acpid

echo "== Configuring systemd-logind to ignore lid switch =="
sed -i 's/^HandleLidSwitch=.*/HandleLidSwitch=ignore/' /etc/systemd/logind.conf
grep -q '^HandleLidSwitch=' /etc/systemd/logind.conf || echo 'HandleLidSwitch=ignore' >> /etc/systemd/logind.conf

sed -i 's/^#\?HandleLidSwitchExternalPower=.*/HandleLidSwitchExternalPower=ignore/' /etc/systemd/logind.conf
grep -q '^HandleLidSwitchExternalPower=' /etc/systemd/logind.conf || echo 'HandleLidSwitchExternalPower=ignore' >> /etc/systemd/logind.conf

echo "== Writing lid handler script =="
cat > /usr/local/bin/lid-shutdown.sh <<'EOF'
#!/bin/bash
STATE="$3"
LOGFILE=/var/log/lid-shutdown.log
case "$STATE" in
  close)
    echo "$(date): Lid closed - shutdown scheduled in 10 min" >> "$LOGFILE"
    shutdown -h +10 "Lid closed - shutting down in 10 minutes"
    ;;
  open)
    echo "$(date): Lid opened - shutdown cancelled" >> "$LOGFILE"
    shutdown -c "Lid reopened - shutdown cancelled" 2>/dev/null || true
    ;;
esac
EOF
chmod +x /usr/local/bin/lid-shutdown.sh

echo "== Writing acpid event rule =="
cat > /etc/acpi/events/lid-shutdown <<'EOF'
event=button/lid.*
action=/usr/local/bin/lid-shutdown.sh %e
EOF

echo "== Restarting services =="
systemctl restart acpid
systemctl enable acpid
systemctl restart systemd-logind

echo "== Done =="
echo "Lid close -> shutdown in 10 min. Lid open before then -> cancelled."
echo "Check /var/log/lid-shutdown.log to confirm events are firing."
