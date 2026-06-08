import '../discord/rpc.dart';
import '../models/track.dart';

class PresenceService {
  final DiscordRPCService _rpcService = DiscordRPCService();
  final String _clientId;
  Track? _currentTrack;
  
  PresenceService({required String clientId}) : _clientId = clientId;
  
  /// Initialize the service
  Future<void> initialize() async {
    await _rpcService.initialize(_clientId);
  }
  
  /// Update presence with track info and optional album artwork URL
  Future<void> updatePresence(Track track, {String? albumArtUrl}) async {
    // Only update if track has changed
    if (_currentTrack == track && albumArtUrl == null) {
      return;
    }
    
    _currentTrack = track;
    
    // Try to initialize if not already
    if (!_rpcService.isConnected) {
      await _rpcService.initialize(_clientId);
    }
    
    await _rpcService.setPresence(
      songTitle: track.title,
      artistName: track.artist,
      elapsed: track.elapsed,
      total: track.duration,
      albumArtUrl: albumArtUrl,
      albumName: track.album,
    );
  }
  
  /// Clear the presence (when no track is playing)
  Future<void> clearPresence() async {
    _currentTrack = null;
    await _rpcService.clearPresence();
  }
  
  /// Dispose and cleanup
  Future<void> dispose() async {
    await _rpcService.dispose();
  }
}