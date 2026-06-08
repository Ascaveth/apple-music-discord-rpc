import 'dart:io';
import 'package:dart_discord_presence/dart_discord_presence.dart';

class DiscordRPCService {
  DiscordRPC? _discord;
  bool _isInitialized = false;
  int _reconnectAttempts = 0;
  static const int maxReconnectAttempts = 5;
  
  /// Initialize Discord RPC
  Future<bool> initialize(String clientId) async {
    if (!DiscordRPC.isAvailable) {
      _log('Discord RPC not available on this platform');
      return false;
    }
    
    try {
      _discord = DiscordRPC();
      
      // Listen for ready events
      _discord!.onReady.listen((event) {
        _log('Discord RPC connected as ${event.user.username}');
        _reconnectAttempts = 0;
      });
      
      // Listen for errors
      _discord!.onError.listen((event) {
        _log('Discord RPC error: $event');
        _handleError();
      });
      
      await _discord!.initialize(clientId);
      _isInitialized = true;
      _reconnectAttempts = 0;
      return true;
    } catch (e) {
      _log('Failed to initialize Discord RPC: $e');
      _isInitialized = false;
      return false;
    }
  }
  
  /// Update presence with track info and optional album artwork URL
  Future<bool> setPresence({
    required String songTitle,
    required String artistName,
    required Duration elapsed,
    required Duration total,
    String? albumArtUrl,
    String? albumName,
  }) async {
    if (!_isInitialized || _discord == null) {
      return false;
    }
    
    try {
      // Create presence with timestamps
      final presence = DiscordPresence(
        type: DiscordActivityType.listening,
        details: songTitle,
        state: albumName != null ? '$artistName • $albumName' : artistName,
        timestamps: DiscordTimestamps.range(
          DateTime.now().subtract(elapsed),
          DateTime.now().add(total - elapsed),
        ),
      );
      
      await _discord!.setPresence(presence);
      return true;
    } catch (e) {
      _log('Failed to set presence: $e');
      _handleError();
      return false;
    }
  }
  
  /// Clear the presence
  Future<void> clearPresence() async {
    if (!_isInitialized || _discord == null) return;
    
    try {
      await _discord!.clearPresence();
    } catch (e) {
      _log('Failed to clear presence: $e');
    }
  }
  
  /// Handle connection errors with retry logic
  void _handleError() {
    _reconnectAttempts++;
    if (_reconnectAttempts < maxReconnectAttempts) {
      _log('Attempting reconnect ($_reconnectAttempts/$maxReconnectAttempts)...');
      Future.delayed(Duration(seconds: 2 * _reconnectAttempts), () {
        _isInitialized = false;
      });
    }
  }
  
  /// Dispose and cleanup
  Future<void> dispose() async {
    if (_discord != null) {
      try {
        await _discord!.dispose();
      } catch (_) {}
      _discord = null;
      _isInitialized = false;
    }
  }
  
  /// Check if connected
  bool get isConnected => _isInitialized;
  
  /// Log message
  void _log(String message) {
    print('[DiscordRPC] $message');
  }
}