#!/bin/bash

# Apple Music Discord RPC - Auto-start setup script

set -e

PLIST_FILE="${1:-launchd/com.ascaveth.apple-music-discord-rpc.plist}"

echo "Installing Apple Music Discord RPC LaunchAgent..."

# Check if running on macOS
if [[ "$(uname)" != "Darwin" ]]; then
    echo "Error: This script only works on macOS"
    exit 1
fi

# Check if plist file exists
if [[ ! -f "$PLIST_FILE" ]]; then
    echo "Error: LaunchAgent plist file not found: $PLIST_FILE"
    exit 1
fi

# Create logs directory
LOG_DIR="$HOME/Library/Logs/apple-music-discord-rpc"
mkdir -p "$LOG_DIR"
echo "Created logs directory: $LOG_DIR"

# Copy plist to LaunchAgents
LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"
mkdir -p "$LAUNCH_AGENTS_DIR"
cp "$PLIST_FILE" "$LAUNCH_AGENTS_DIR/com.ascaveth.apple-music-discord-rpc.plist"
echo "Copied plist to: $LAUNCH_AGENTS_DIR"

# Unload existing agent if running
launchctl unload "$LAUNCH_AGENTS_DIR/com.ascaveth.apple-music-discord-rpc.plist" 2>/dev/null || true

# Load the agent
launchctl load "$LAUNCH_AGENTS_DIR/com.ascaveth.apple-music-discord-rpc.plist"
echo "LaunchAgent loaded successfully!"

echo ""
echo "Apple Music Discord RPC has been installed and will start automatically on login."
echo "To start it immediately, run: launchctl start com.ascaveth.apple-music-discord-rpc"
echo "To view logs: tail -f $LOG_DIR/stdout.log"