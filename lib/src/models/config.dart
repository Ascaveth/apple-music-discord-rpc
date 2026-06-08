import 'dart:io';

class AppConfig {
  final String discordClientId;
  final int pollingIntervalSeconds;
  final String logPath;
  
  const AppConfig({
    required this.discordClientId,
    required this.pollingIntervalSeconds,
    required this.logPath,
  });
  
  /// Default configuration
  static const AppConfig defaults = AppConfig(
    discordClientId: 'YOUR_CLIENT_ID_HERE',
    pollingIntervalSeconds: 2,
    logPath: '~/Library/Logs/apple-music-discord-rpc',
  );
  
  /// Load configuration from file and environment variables
  static AppConfig load() {
    // Try to load from config file first
    String? clientId;
    int pollingInterval = defaults.pollingIntervalSeconds;
    String logPath = defaults.logPath;
    
    // Check for config file
    final configFile = File('config.json');
    if (configFile.existsSync()) {
      try {
        final content = configFile.readAsStringSync();
        // Simple JSON parsing without dart:convert dependency
        clientId = _extractJsonValue(content, 'discordClientId');
        final pollingStr = _extractJsonValue(content, 'pollingIntervalSeconds');
        if (pollingStr != null) {
          pollingInterval = int.tryParse(pollingStr) ?? pollingInterval;
        }
        logPath = _extractJsonValue(content, 'logPath') ?? logPath;
      } catch (_) {
        // Ignore config file errors
      }
    }
    
    // Override with environment variables
    clientId = Platform.environment['DISCORD_CLIENT_ID'] ?? clientId ?? defaults.discordClientId;
    final envPolling = Platform.environment['POLLING_INTERVAL_SECONDS'];
    if (envPolling != null) {
      pollingInterval = int.tryParse(envPolling) ?? pollingInterval;
    }
    final envLogPath = Platform.environment['APPLE_MUSIC_RPC_LOG_PATH'];
    if (envLogPath != null) {
      logPath = envLogPath;
    }
    
    return AppConfig(
      discordClientId: clientId,
      pollingIntervalSeconds: pollingInterval,
      logPath: logPath,
    );
  }
  
  /// Simple JSON value extraction
  static String? _extractJsonValue(String content, String key) {
    final regex = RegExp('"$key"\\s*:\\s*"([^"]*)"');
    final match = regex.firstMatch(content);
    return match?.group(1);
  }
  
  /// Get absolute log path
  String get absoluteLogPath {
    if (logPath.startsWith('~/')) {
      return logPath.replaceFirst('~', Platform.environment['HOME'] ?? '');
    }
    return logPath;
  }
}