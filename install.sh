#!/bin/bash

# Spotify Ad Muter - Installer
# Creates the ad muter script and sets it to run on startup via LaunchAgent

set -e

SCRIPT_DIR="$HOME/.local/bin"
SCRIPT_PATH="$SCRIPT_DIR/spotify-ad-muter.sh"
PLIST_PATH="$HOME/Library/LaunchAgents/com.user.spotify-ad-muter.plist"
LOG_PATH="$HOME/Library/Logs/spotify-ad-muter.log"

echo "=== Spotify Ad Muter Installer ==="
echo

# Create directories
mkdir -p "$SCRIPT_DIR"
mkdir -p "$HOME/Library/LaunchAgents"
mkdir -p "$HOME/Library/Logs"

# Create the ad muter script
echo "Creating ad muter script at $SCRIPT_PATH..."
cat > "$SCRIPT_PATH" << 'SCRIPT'
#!/bin/bash

# Spotify Ad Muter
# Polls Spotify and mutes when ads play, unmutes when music returns

POLL_INTERVAL=1
MUTED=false
SAVED_VOLUME=50

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1"
}

log "Spotify Ad Muter started"

while true; do
    # Check if Spotify is running
    if ! pgrep -x "Spotify" > /dev/null; then
        sleep $POLL_INTERVAL
        continue
    fi

    # Get player state
    STATE=$(osascript -e 'tell application "Spotify" to get player state' 2>/dev/null)

    if [[ "$STATE" != "playing" ]]; then
        sleep $POLL_INTERVAL
        continue
    fi

    # Get current track's spotify URL
    TRACK_URL=$(osascript -e 'tell application "Spotify" to get spotify url of current track' 2>/dev/null)

    # Check if it's an ad (ads have spotify:ad: prefix)
    if [[ "$TRACK_URL" == spotify:ad:* ]]; then
        if [[ "$MUTED" == false ]]; then
            SAVED_VOLUME=$(osascript -e 'tell application "Spotify" to get sound volume' 2>/dev/null)
            osascript -e 'tell application "Spotify" to set sound volume to 0'
            MUTED=true
            log "AD DETECTED - Muted (saved volume: $SAVED_VOLUME)"
        fi
    else
        if [[ "$MUTED" == true ]]; then
            osascript -e "tell application \"Spotify\" to set sound volume to $SAVED_VOLUME"
            MUTED=false
            TRACK_NAME=$(osascript -e 'tell application "Spotify" to get name of current track' 2>/dev/null)
            log "Music resumed: $TRACK_NAME - Unmuted"
        fi
    fi

    sleep $POLL_INTERVAL
done
SCRIPT

chmod +x "$SCRIPT_PATH"
echo "Done."

# Create LaunchAgent plist
echo "Creating LaunchAgent at $PLIST_PATH..."
cat > "$PLIST_PATH" << PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.user.spotify-ad-muter</string>
    <key>ProgramArguments</key>
    <array>
        <string>$SCRIPT_PATH</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>StandardOutPath</key>
    <string>$LOG_PATH</string>
    <key>StandardErrorPath</key>
    <string>$LOG_PATH</string>
</dict>
</plist>
PLIST

echo "Done."

# Unload existing agent if running
echo "Loading LaunchAgent..."
launchctl unload "$PLIST_PATH" 2>/dev/null || true
launchctl load "$PLIST_PATH"
echo "Done."

echo
echo "=== Installation Complete ==="
echo
echo "The Spotify Ad Muter is now running and will start automatically on login."
echo
echo "Useful commands:"
echo "  View logs:     tail -f $LOG_PATH"
echo "  Stop:          launchctl unload $PLIST_PATH"
echo "  Start:         launchctl load $PLIST_PATH"
echo "  Uninstall:     launchctl unload $PLIST_PATH && rm $SCRIPT_PATH $PLIST_PATH"
echo
