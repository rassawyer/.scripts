# Sourced by the Bash inventory tools before any maintenance or file writes.
SCRIPTS_DIR="$HOME/.scripts"
unset MACHINE_ID
if [[ -f "$SCRIPTS_DIR/machine.env" ]]; then
    source "$SCRIPTS_DIR/machine.env"
fi

if [[ ! ${MACHINE_ID:-} =~ ^[a-zA-Z0-9_-]+$ ]]; then
    echo "Set MACHINE_ID in ~/.scripts/machine.env using letters, digits, underscores or hyphens." >&2
    exit 1
fi

LIST_DIR="$SCRIPTS_DIR/lists/$MACHINE_ID"
if [[ -L "$SCRIPTS_DIR/lists" || -L "$LIST_DIR" ]]; then
    echo "Refusing to write inventories through a directory symlink." >&2
    exit 1
fi
