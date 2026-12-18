#!/bin/sh
# Consolidated workstation setup script for Nordisk Film Shortcut.
# Safe for Apple Remote Desktop (Send UNIX Command as root) and standard sh/zsh.
# Pairs with "SCN Workstations Defaults.mobileconfig".

# ------------------------------------------------------------------------------
# 1. Printers: Remove legacy queues and configure IPP Everywhere queues
# ------------------------------------------------------------------------------
echo "[1/3] Configuring printers..."
QUEUES=$(/usr/bin/lpstat -v 2>/dev/null | /usr/bin/awk 'tolower($0) ~ /adminprinter|frontprinter/ { sub(/:$/, "", $3); print $3 }')
if [ -n "$QUEUES" ]; then
    echo "$QUEUES" | while IFS= read -r queue; do
        [ -n "$queue" ] && /usr/sbin/lpadmin -x "$queue"
    done
fi

for printer in adminprinter.nfscn.io frontprinter.nfscn.io; do
    /usr/sbin/lpadmin \
        -p "$printer" \
        -D "$printer" \
        -v "ipp://${printer}/ipp/print" \
        -m everywhere \
        -o printer-is-shared=false \
        -E || echo "Warning: failed to add printer $printer (is it reachable on the network?)"
done

# ------------------------------------------------------------------------------
# 2. Network: Disable Wi-Fi service (wired workstations)
# ------------------------------------------------------------------------------
echo "[2/3] Disabling Wi-Fi..."
if /usr/sbin/networksetup -listallnetworkservices 2>/dev/null | /usr/bin/grep -qx "Wi-Fi"; then
    /usr/sbin/networksetup -setnetworkserviceenabled "Wi-Fi" off || true
fi

# ------------------------------------------------------------------------------
# 3. Refresh UI so MDM Finder/Dock/WindowManager defaults apply immediately
# ------------------------------------------------------------------------------
echo "[3/3] Refreshing UI..."
CONSOLE_USER=$(/usr/bin/stat -f '%Su' /dev/console 2>/dev/null)
if [ -n "$CONSOLE_USER" ] && [ "$CONSOLE_USER" != "root" ] && [ "$CONSOLE_USER" != "loginwindow" ]; then
    /usr/bin/sudo -u "$CONSOLE_USER" /usr/bin/killall Finder Dock WindowManager 2>/dev/null || true
fi

echo "Done."
exit 0
