#!/usr/bin/env bash
# /usr/local/bin/update_local_ip.sh
# --------------------------------------------------------------
# Determine the primary IPv4 address on the host and expose it as
# an environment variable called LOCAL_IP.
# --------------------------------------------------------------

# ----------- CONFIGURATION ------------------------------------
# If you *always* want a specific interface, set it here:
#   INTERFACE="wlp2s0"   # Wi‑Fi example
#   INTERFACE="enp3s0"   # Ethernet example
# Leave empty to let the script auto‑detect the interface with the
# default route (the usual “primary” interface).
INTERFACE="${INTERFACE:-}"

# ----------- HELPERS -----------------------------------------
log() { echo "[update_local_ip] $*" >&2; }

# Resolve the interface to use:
if [[ -z "$INTERFACE" ]]; then
    # Grab the interface that holds the default route (IPv4)
    INTERFACE=$(ip -4 route show default | awk '{print $5}' | head -n1)
    if [[ -z "$INTERFACE" ]]; then
        log "Unable to determine primary interface."
        exit 1
    fi
fi

# Get the IPv4 address assigned to that interface:
IP=$(ip -4 addr show dev "$INTERFACE" \
      | awk '/inet / {sub(/\/.*/, "", $2); print $2}' | head -n1)

if [[ -z "$IP" ]]; then
    log "No IPv4 address found on interface $INTERFACE."
    exit 1
fi

# If there is a second IP, e.g., Ethernet and Wi-Fi both active, set that as 
# "LOCAL_IP2".
INTERFACE2=$(ip -4 route show default | awk '{print $5}' | tail -n1)

if [[ "$INTERFACE" != "$INTERFACE2" ]]; then
	# Create and set IP2 variable
	IP2=$(ip -4 addr show dev "$INTERFACE2" \
	| awk '/inet / {sub(/\/.*/, "", $2); print $2}' | head -n1)
fi

if [[ -z "$IP2" ]]; then
	log "No IPv4 address found on interface $INTERFACE2."
	exit 1
fi

# Write the export line to a temporary file, then atomically replace:
TMP=$(mktemp)
printf "export LOCAL_IP=%s\n" "$IP" >"$TMP"
mv "$TMP" /run/local_ip.env
log "Set LOCAL_IP=$IP (interface $INTERFACE)"

# Write the export for IP2 to a temporary file, then automatically replace:
TMP2=$(mktemp)
printf "export LOCAL_IP2=%s\n" "$IP2" >"$TMP2"
mv "$TMP2" /run/local_ip2.env
log "Set LOCAL_IP2=$IP2 (interface $INTERFACE2)"
# Make files world readable
chmod 644 /run/local_ip.env
chmod 644 /run/local_ip2.env
exit 0
