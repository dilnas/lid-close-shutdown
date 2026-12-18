# lid-close-shutdown

Linux: closing the laptop lid shuts down after 10 minutes; opening it cancels.

## Install
```
sudo ./setup-lid-shutdown.sh
```
Installs `acpid`, sets logind to ignore the lid, and adds an acpid rule. Log: `/var/log/lid-shutdown.log`. Debian/Kali/Ubuntu.
