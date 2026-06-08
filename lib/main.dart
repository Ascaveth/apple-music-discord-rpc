import 'dart:async';
import 'dart:io';
import 'src/daemon.dart';
import 'src/services/presence_service.dart';
import 'src/services/file_logger.dart';
import 'src/services/imgur_service.dart';
import 'src/apple_music/provider.dart';
import 'src/models/config.dart';

late FileLogger _logger;
late AppConfig _config;
late ImgurService _imgurService;

Future<void> main() async {
  // Load configuration
  _config = AppConfig.load();
  
  // Initialize file logger
  _logger = FileLogger(logPath: _config.absoluteLogPath);
  await _logger.init();
  
  _logger.info('Apple Music Discord RPC starting...');
  
  // Check platform support
  if (!Platform.isMacOS) {
    _logger.severe('This application only supports macOS');
    exit(1);
  }
  
  // Initialize daemon
  final daemon = Daemon();
  if (!daemon.acquire()) {
    _logger.severe('Another instance is already running. Exiting.');
    exit(1);
  }
  
  // Initialize services
  final appleMusicProvider = AppleMusicProvider(pollingInterval: _config.pollingIntervalSeconds);
  final presenceService = PresenceService(clientId: _config.discordClientId);
  _imgurService = ImgurService();
  
  // Handle shutdown signals
  ProcessSignal.sigterm.watch().listen((signal) async {
    _logger.info('Received shutdown signal, cleaning up...');
    await presenceService.clearPresence();
    await presenceService.dispose();
    daemon.release();
    _logger.close();
    exit(0);
  });
  
  ProcessSignal.sigint.watch().listen((signal) async {
    _logger.info('Received interrupt signal, cleaning up...');
    await presenceService.clearPresence();
    await presenceService.dispose();
    daemon.release();
    _logger.close();
    exit(0);
  });
  
  // Start tracking
  _logger.info('Starting Apple Music tracking (polling every ${_config.pollingIntervalSeconds}s)...');
  _logger.info('Imgur cache initialized');
  
  await for (final track in appleMusicProvider.trackStream) {
    if (track != null) {
      _logger.info('Now playing: ${track.title} - ${track.artist}');
      
      // Try to upload artwork to Imgur if track has artwork
      String? albumArtUrl;
      if (track.hasArtwork) {
        final artworkPath = await appleMusicProvider.extractArtworkToFile();
        if (artworkPath != null) {
          final artworkFile = File(artworkPath);
          if (artworkFile.existsSync()) {
            final imageData = artworkFile.readAsBytesSync();
            final cacheKey = _imgurService.generateKey(track.artist, track.album ?? '');
            albumArtUrl = await _imgurService.uploadImage(imageData, cacheKey);
            if (albumArtUrl != null) {
              _logger.info('Artwork uploaded to Imgur: ${albumArtUrl}');
            }
          }
        }
      }
      
      await presenceService.updatePresence(
        track,
        albumArtUrl: albumArtUrl,
      );
    } else {
      _logger.info('No track playing');
      await presenceService.clearPresence();
    }
  }
}