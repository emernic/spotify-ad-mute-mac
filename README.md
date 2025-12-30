# Spotify Ad Muter for Mac

Automatically mutes Spotify when ads play, unmutes when music returns.

## Install

Open Terminal and run:

```bash
curl -fsSL https://raw.githubusercontent.com/emernic/spotify-ad-mute-mac/main/install.sh | bash
```

## Uninstall

```bash
launchctl unload ~/Library/LaunchAgents/com.user.spotify-ad-muter.plist
rm ~/.local/bin/spotify-ad-muter.sh ~/Library/LaunchAgents/com.user.spotify-ad-muter.plist
```
