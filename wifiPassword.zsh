#!/bin/env zsh

# Configuration
CONN_DIR="/etc/NetworkManager/system-connections"

# Function to extract SSID and PSK from a file
extract_creds() {
  local file="$1"
  local target_ssid="$2"
  
  # Extract SSID line (handle potential whitespace)
  local ssid_line=$(grep -h '^ssid=' "$file" 2>/dev/null | head -n 1)
  local ssid="${ssid_line#ssid=}"
  ssid="${ssid%% *}" # Trim trailing spaces if any
  
  # If filtering by SSID and this doesn't match, skip
  if [[ -n "$target_ssid" && "$ssid" != "$target_ssid" ]]; then
    return
  fi
  
  # Extract PSK line
  local psk_line=$(grep -h '^psk=' "$file" 2>/dev/null | head -n 1)
  local psk="${psk_line#psk=}"
  
  if [[ -n "$ssid" ]]; then
    echo "SSID: $ssid"
    if [[ -n "$psk" ]]; then
      echo "PSK:  $psk"
    else
      echo "PSK:  (not found or WPA2-Enterprise)"
    fi
    echo "---"
  fi
}

# Parse CLI arguments
TARGET_SSID=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    -ssid|--ssid)
      TARGET_SSID="$2"
      shift 2
      ;;
    *)
      echo "Unknown option: $1"
      echo "Usage: $0 [-ssid <network_name>]"
      exit 1
      ;;
  esac
done

# If no SSID provided via CLI, prompt interactively
if [[ -z "$TARGET_SSID" ]]; then
  read "TARGET_SSID?Enter SSID to search (leave blank for all): "
fi

# Check if directory exists
if [[ ! -d "$CONN_DIR" ]]; then
  echo "Error: Directory $CONN_DIR does not exist."
  exit 1
fi

# Check if we have permission to read (though we call sudo inside the loop, good to check dir access)
if [[ ! -r "$CONN_DIR" ]]; then
  echo "Error: Permission denied reading $CONN_DIR. Try running with sudo?"
  exit 1
fi

found_any=false

# Enable NULL_GLOB to prevent "no matches found" error in zsh if directory is empty
setopt NULL_GLOB

for file in "$CONN_DIR"/*; do
  # Skip if not a regular file (handles symlinks or weird entries)
  [[ -f "$file" ]] || continue
  
  # We need sudo for grep, but we can't easily pass the function to sudo.
  # So we run the grep commands directly here with sudo, passing the file path.
  
  # Extract SSID
  local ssid_line=$(sudo grep -h '^ssid=' "$file" 2>/dev/null | head -n 1)
  local ssid="${ssid_line#ssid=}"
  ssid="${ssid%% *}"
  
  # Filter check
  if [[ -n "$TARGET_SSID" && "$ssid" != "$TARGET_SSID" ]]; then
    continue
  fi
  
  # Extract PSK
  local psk_line=$(sudo grep -h '^psk=' "$file" 2>/dev/null | head -n 1)
  local psk="${psk_line#psk=}"
  
  if [[ -n "$ssid" ]]; then
    echo "File: $file"
    echo "SSID: $ssid"
    if [[ -n "$psk" ]]; then
      echo "PSK:  $psk"
    else
      echo "PSK:  (not found or WPA2-Enterprise)"
    fi
    echo "---"
    found_any=true
  fi
done

unsetopt NULL_GLOB

if [[ "$found_any" == "false" ]]; then
  if [[ -n "$TARGET_SSID" ]]; then
    echo "No network found matching SSID: $TARGET_SSID"
  else
    echo "No saved networks found in $CONN_DIR"
  fi
fi
