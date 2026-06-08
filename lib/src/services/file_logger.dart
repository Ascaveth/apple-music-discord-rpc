import 'dart:io';
import 'dart:async';

class FileLogger {
  final String logPath;
  final String logFileName;
  late File _logFile;
  IOSink? _sink;
  bool _isInitialized = false;
  
  FileLogger({
    required this.logPath,
    this.logFileName = 'apple-music-discord-rpc.log',
  });
  
  /// Initialize the logger
  Future<void> init() async {
    if (_isInitialized) return;
    
    // Create log directory if it doesn't exist
    final dir = Directory(logPath);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    
    // Create log file
    _logFile = File('$logPath/$logFileName');
    
    // Rotate log if it's too large (10MB)
    if (_logFile.existsSync() && _logFile.lengthSync() > 10 * 1024 * 1024) {
      _rotateLog();
    }
    
    // Open file for writing
    final file = File('$logPath/$logFileName');
    _sink = file.openWrite(mode: FileMode.append);
    _isInitialized = true;
  }
  
  /// Log a message
  void log(String level, String message) {
    if (!_isInitialized || _sink == null) {
      // Fallback to stdout if logger not initialized
      final timestamp = DateTime.now().toIso8601String();
      print('[$timestamp] [$level] $message');
      return;
    }
    
    try {
      final timestamp = DateTime.now().toIso8601String();
      final logMessage = '[$timestamp] [$level] $message\n';
      
      // Write to file
      _sink!.write(logMessage);
      _sink!.flush();
      
      // Also print to stdout for debugging
      print(logMessage.trim());
    } catch (_) {
      // Ignore write errors
    }
  }
  
  /// Log info level
  void info(String message) => log('INFO', message);
  
  /// Log warning level
  void warning(String message) => log('WARNING', message);
  
  /// Log error level
  void error(String message) => log('ERROR', message);
  
  /// Log severe level
  void severe(String message) => log('SEVERE', message);
  
  /// Rotate log file (keep last 7 days)
  void _rotateLog() {
    try {
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final rotatedFileName = '${logFileName.replaceAll('.log', '')}_$timestamp.log';
      _logFile.renameSync('$logPath/$rotatedFileName');
      
      // Delete old logs (keep last 7)
      _deleteOldLogs();
    } catch (_) {
      // Ignore rotation errors
    }
  }
  
  /// Delete old log files
  void _deleteOldLogs() {
    try {
      final dir = Directory(logPath);
      final files = dir.listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.log'))
          .toList();
      
      // Sort by modified date (oldest first)
      files.sort((a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()));
      
      // Keep only last 7 files
      if (files.length > 7) {
        for (var i = 0; i < files.length - 7; i++) {
          files[i].deleteSync();
        }
      }
    } catch (_) {
      // Ignore delete errors
    }
  }
  
  /// Close the logger
  void close() {
    try {
      _sink?.flush();
      _sink?.close();
      _sink = null;
      _isInitialized = false;
    } catch (_) {
      // Ignore close errors
    }
  }
}