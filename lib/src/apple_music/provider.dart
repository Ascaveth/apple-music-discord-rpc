import 'dart:async';
import 'dart:io';
import '../models/track.dart';

class AppleMusicProvider {
  StreamController<Track?>? _trackController;
  Timer? _pollTimer;
  int _pollingInterval;
  
  AppleMusicProvider({int pollingInterval = 2}) : _pollingInterval = pollingInterval;
  
  /// Stream of track changes
  Stream<Track?> get trackStream {
    _trackController ??= StreamController<Track?>.broadcast();
    _startPolling();
    return _trackController!.stream;
  }
  
  void _startPolling() {
    // Poll based on configured interval
    _pollTimer = Timer.periodic(Duration(seconds: _pollingInterval), (_) async {
      final track = await _getCurrentTrack();
      _trackController?.add(track);
    });
    
    // Also get initial track
    _getCurrentTrack().then((track) {
      _trackController?.add(track);
    });
  }
  
  Future<Track?> _getCurrentTrack() async {
    try {
      // Try with "Music" app first (macOS Catalina+)
      var result = await Process.run('osascript', [
        '-e',
        '''
        try
            tell application "Music"
                if player state is playing then
                    set trackName to name of current track
                    set artistName to artist of current track
                    set albumName to album of current track
                    set durationSecs to duration of current track
                    set playerPos to player position
                    set hasArtwork to false
                    try
                        set artworkData to artwork of current track
                        if artworkData is not missing value then
                            set hasArtwork to true
                        end if
                    end try
                    return trackName & "|" & artistName & "|" & albumName & "|" & durationSecs & "|" & playerPos & "|" & hasArtwork
                else
                    return "NOT_PLAYING"
                end if
            end tell
        on error
            return "ERROR"
        end try
        '''
      ]);
      
      var output = result.stdout.toString().trim();
      
      // If Music fails, try Apple Music (older macOS)
      if (output == 'ERROR' || output.isEmpty) {
        result = await Process.run('osascript', [
          '-e',
          '''
          try
              tell application "Apple Music"
                  if player state is playing then
                      set trackName to name of current track
                      set artistName to artist of current track
                      set albumName to album of current track
                      set durationSecs to duration of current track
                      set playerPos to player position
                      set hasArtwork to false
                      try
                          set artworkData to artwork of current track
                          if artworkData is not missing value then
                              set hasArtwork to true
                          end if
                      end try
                      return trackName & "|" & artistName & "|" & albumName & "|" & durationSecs & "|" & playerPos & "|" & hasArtwork
                  else
                      return "NOT_PLAYING"
                  end if
              end tell
          on error
              return "ERROR"
          end try
          '''
        ]);
        output = result.stdout.toString().trim();
      }
      
      if (output == 'NOT_PLAYING' || output == 'ERROR' || output.isEmpty) {
        return null;
      }
      
      final parts = output.split('|');
      if (parts.length >= 5) {
        // AppleScript may use comma as decimal separator, replace with period
        final durationStr = parts[3].replaceAll(',', '.');
        final elapsedStr = parts[4].replaceAll(',', '.');
        
        final durationSecs = double.tryParse(durationStr) ?? 0;
        final elapsedSecs = double.tryParse(elapsedStr) ?? 0;
        
        // Check if track has artwork
        final hasArtwork = parts.length >= 6 && parts[5].toLowerCase() == 'true';
        
        return Track(
          title: parts[0],
          artist: parts[1],
          album: parts[2],
          hasArtwork: hasArtwork,
          duration: Duration(milliseconds: (durationSecs * 1000).round()),
          elapsed: Duration(milliseconds: (elapsedSecs * 1000).round()),
        );
      }
      
      return null;
    } catch (e) {
      print('Error getting track: $e');
      return null;
    }
  }
  
  /// Extract artwork from Apple Music and save to temp file
  Future<String?> extractArtworkToFile() async {
    try {
      final tempPath = '/tmp/apple_music_artwork.jpg';
      final tempFile = File(tempPath);
      
      // Delete existing temp file
      if (tempFile.existsSync()) {
        tempFile.deleteSync();
      }
      
      // Use AppleScript to extract artwork
      final script = '''
      tell application "Music"
          if player state is playing then
              try
                  set artworkData to artwork of current track
                  if artworkData is not missing value then
                      set pngData to data of artworkData
                      do shell script "echo -n '' > ${tempPath.replaceAll("'", "'\"'\"'")}"
                      set fid to open for access POSIX file "${tempPath.replaceAll("'", "'\"'\"'")}" with write permission
                      write pngData to fid
                      close access fid
                      return "OK"
                  else
                      return "NO_ARTWORK"
                  end if
              on error
                  return "ERROR"
              end try
          else
              return "NOT_PLAYING"
          end if
      end tell
      ''';
      
      final result = await Process.run('osascript', ['-e', script]);
      final output = result.stdout.toString().trim();
      
      if (output == 'OK' && tempFile.existsSync()) {
        return tempPath;
      }
      
      return null;
    } catch (e) {
      print('Error extracting artwork: $e');
      return null;
    }
  }
  
  /// Cleanup resources
  void dispose() {
    _pollTimer?.cancel();
    _trackController?.close();
    _pollTimer = null;
    _trackController = null;
  }
}