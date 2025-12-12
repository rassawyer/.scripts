#! /bin/bash

# /etc/NetworkManager/dispatcher.d/90-update-local-ip
#!/usr/bin/env bash
#
# Dispatcher for keeping $LOCAL_IP up‑to‑date.
# Runs the updater script on:
#   • dhcp4-change   – DHCP lease added/renewed/removed
#   • up             – Interface becomes active (covers static IPs, bridges, etc.)
#   • down           – Clears the variable when the interface disappears.
#
# Arguments:
#   $1 = interface name (e.g. wlp2s0)
#   $2 = event name (up, down, dhcp4-change, …)

INTERFACE="$1"
EVENT="$2"

# Path to the updater we wrote earlier
UPDATER="/usr/local/bin/update_local_ip.sh"

log() {
    logger -t nm-dhcp-ip "[$INTERFACE] $EVENT – ${1:-triggering updater}"
}

case "$EVENT" in
    dhcp4-change)
        log "DHCP lease changed"
        "$UPDATER"
        ;;
    up)
        # Covers static IPs, bridges, manual ip commands, etc.
        log "Interface up – ensure IP is recorded"
        "$UPDATER"
        ;;
    down)
        # When the interface disappears we clear the env file so callers
        # don’t keep a stale address.
        log "Interface down – clearing LOCAL_IP"
        rm -f /run/local_ip.env
        ;;
    *)
        # Ignore all other events (wifi‑scan, carrier, etc.)
        ;;
esac

exit 0
