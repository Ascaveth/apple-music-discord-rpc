# Apple Music Discord RPC

A lightweight daemon that displays your currently playing Apple Music track as Discord Rich Presence.

![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)
![Platform](https://img.shields.io/badge/Platform-macOS-blue.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

## Features

- **Real-time tracking**: Updates Discord when you play, pause, or change tracks
- **Rich Presence display**: Shows song title, artist, album, and progress bar
- **Album artwork support**: Uploads album artwork to Imgur for display
- **Lightweight**: Written in Dart with minimal resource usage
- **Easy setup**: No complex configuration required
- **Background daemon**: Runs silently in the background
- **Configurable**: JSON config file and environment variables supported

## Discord Rich Presence Output

When playing a song, Discord displays:

<img width="330" height="455" alt="image" src="https://github.com/user-attachments/assets/4ee1c3c6-62a6-4b0a-80eb-c96e3df1b230" />
<img width="466" height="196" alt="image" src="https://github.com/user-attachments/assets/7d0d8725-743a-42e1-bed3-815a1f38814c" />


**Fields:**
- **Activity**: 🎵 Listening to Apple Music
- **Details**: Song title
- **State**: Artist Name • Album Name
- **Progress Bar**: Shows elapsed/remaining time (via timestamps)

## Requirements

- macOS (Ventura or later)
- Apple Music app
- Discord desktop app (with Activity Privacy enabled)
- Dart 3.0+ and pub

## Installation

### From Source

```bash
# Clone the repository
git clone https://github.com/Ascaveth/apple-music-discord-rpc.git
cd apple-music-discord-rpc

# Get dependencies
dart pub get

# Build the project
dart compile exe bin/apple_music_discord_rpc.dart -o apple-music-discord-rpc

# Run the daemon
./apple-music-discord-rpc
```

### Using Homebrew (coming soon)

```bash
brew install apple-music-discord-rpc
```

## Configuration

### Discord Client ID

1. Go to [Discord Developer Portal](https://discord.com/developers/applications)
2. Create a new application or use an existing one
3. Copy your Client ID
4. Update the config.json file or set the environment variable:

**Option 1: config.json**
```bash
cp config.example.json config.json
# Edit config.json and replace YOUR_CLIENT_ID_HERE with your actual Client ID
```

**Option 2: Environment Variable**
```bash
export DISCORD_CLIENT_ID="your_client_id_here"
```

### Imgur Client ID (Optional - for album artwork)

For album artwork support, you need an Imgur Client ID:

1. Go to [Imgur API](https://api.imgur.com/oauth2/addclient)
2. Register your application
3. Copy the Client ID

**Option 1: config.json**
Add to config.json:
```json
{
  "discordClientId": "YOUR_CLIENT_ID_HERE",
  "imgurClientId": "YOUR_IMGUR_CLIENT_ID",
  "pollingIntervalSeconds": 2,
  "logPath": "~/Library/Logs/apple-music-discord-rpc"
}
```

**Option 2: Environment Variable**
```bash
export IMGUR_CLIENT_ID="your_imgur_client_id"
```

### Configuration Options

| Option | Config Key | Environment Variable | Default |
|--------|------------|---------------------|---------|
| Discord Client ID | `discordClientId` | `DISCORD_CLIENT_ID` | `YOUR_CLIENT_ID_HERE` |
| Imgur Client ID | `imgurClientId` | `IMGUR_CLIENT_ID` | `YOUR_IMGUR_CLIENT_ID` |
| Polling Interval | `pollingIntervalSeconds` | `POLLING_INTERVAL_SECONDS` | `2` |
| Log Path | `logPath` | `APPLE_MUSIC_RPC_LOG_PATH` | `~/Library/Logs/apple-music-discord-rpc` |

### Discord Permissions

To enable Rich Presence:

1. Open Discord desktop app
2. Go to **User Settings → Activity Privacy**
3. Enable "Display current activity as a status message"

## Usage

1. **Start Discord** and log in
2. **Open Apple Music** and play a song
3. **Run the daemon**:

```bash
./apple-music-discord-rpc
```

4. The daemon will automatically detect and display your current track

### Daemon Options

```bash
# Run in foreground (logs to stdout)
./apple-music-discord-rpc

# Run in background (logs to ~/Library/Logs/apple-music-discord-rpc)
nohup ./apple-music-discord-rpc &
```

## Auto-start on Login

To automatically start the daemon when you log in:

```bash
./scripts/install.sh launchd/com.ascaveth.apple-music-discord-rpc.plist
```

### Manage the daemon

```bash
# Start
launchctl start com.ascaveth.apple-music-discord-rpc

# Stop
launchctl stop com.ascaveth.apple-music-discord-rpc

# Check status
launchctl print gui/$(id -u)/com.ascaveth.apple-music-discord-rpc

# View logs
tail -f ~/Library/Logs/apple-music-discord-rpc/
```

## macOS Permissions

The app uses AppleScript to read Apple Music's current track. macOS may ask for Automation permission the first time.

**To grant permission:**
1. Go to **System Settings → Privacy & Security → Automation**
2. Find this app and enable access to **Music**

## Technical Stack

- **Language**: Dart
- **Discord Integration**: [dart_discord_presence](https://pub.dev/packages/dart_discord_presence)
- **Image Upload**: Imgur API (anonymous upload)
- **Concurrency**: async-await
- **Logging**: File-based logging with rotation
- **Auto-start**: macOS LaunchAgent
- **Music Detection**: AppleScript (`osascript`)

## Project Structure

```
apple-music-discord-rpc/
├── lib/
│   ├── main.dart                 # Main entry point
│   └── src/
│       ├── daemon.dart           # PID file, signal handling
│       ├── discord/
│       │   └── rpc.dart          # Discord Rich Presence
│       ├── apple_music/
│       │   └── provider.dart     # AppleScript integration
│       ├── models/
│       │   ├── track.dart        # Track data model
│       │   └── config.dart       # Configuration model
│       └── services/
│           ├── presence_service.dart  # Presence management
│           ├── file_logger.dart       # File-based logging
│           └── imgur_service.dart     # Imgur image upload
├── bin/
│   └── apple_music_discord_rpc.dart  # Executable entry point
├── pubspec.yaml
├── config.json                   # User configuration (not committed)
├── config.example.json           # Example configuration
├── .gitignore
├── launchd/
│   └── com.ascaveth.apple-music-discord-rpc.plist  # LaunchAgent config
└── scripts/
    └── install.sh              # Auto-start setup script
```

## Building

```bash
# Get dependencies
dart pub get

# Compile executable
dart compile exe bin/apple_music_discord_rpc.dart -o apple-music-discord-rpc

# The binary will be at:
# apple-music-discord-rpc
```

## Troubleshooting

**Discord not detected:**
- Ensure Discord desktop app is running
- Check that you're logged in

**Activity not showing:**
- Verify Activity Privacy is enabled in Discord settings
- Check that Apple Music is actually playing a song

**Permission denied:**
- Grant Automation permission in System Settings

**Imgur upload failed:**
- Check your Imgur Client ID is correct
- Ensure you have internet connectivity

## Planned Features

### 🎨 Dynamic Album Artwork in Discord Rich Presence

**Status:** Research/Exploration Phase

**Description:**
Display the actual album artwork as the large image in Discord Rich Presence instead of just showing the album name as text.

**Current Limitation:**
Discord's Rich Presence API requires images to be pre-registered as application assets in the Discord Developer Portal. External URLs for images are not natively supported by the `dart_discord_presence` package.

**Potential Solutions:**

1. **Direct URL Support** (Pending Discord API Update)
   - If Discord adds support for external URLs, the Imgur service is already in place
   - Album artwork is being extracted and uploaded to Imgur
   - Would only require a library update to support direct URL display

2. **Custom RPC Implementation**
   - Implement raw WebSocket connection to Discord's Gateway
   - Bypass the `dart_discord_presence` library limitations
   - Higher complexity, potential API TOS concerns

3. **Pre-uploaded Asset Strategy**
   - User manually uploads album artwork to Discord Developer Portal
   - App references by asset name
   - Not practical for dynamically changing artwork

**Current Workaround:**
- Album name is displayed as the "large image text" in Discord
- Album artwork is extracted and uploaded to Imgur (for future use)
- Artwork files are cached locally for potential features (tray icon, etc.)

**When this will be implemented:**
This feature depends on Discord's API supporting external URLs for Rich Presence images. The Imgur service and artwork extraction are already in place, so implementation will be straightforward once Discord adds support.

## License

MIT License - See [LICENSE](LICENSE) for details.

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.
