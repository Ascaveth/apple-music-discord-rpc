import 'dart:io';

class Daemon {
  File? _pidFile;
  int? _pid;
  
  static const String _pidFilePath = '/tmp/apple-music-discord-rpc.pid';
  
  /// Attempts to acquire the PID file. Returns true if successful.
  bool acquire() {
    _pidFile = File(_pidFilePath);
    
    // Check if PID file exists
    if (_pidFile!.existsSync()) {
      final existingPid = int.tryParse(_pidFile!.readAsStringSync().trim());
      
      // Check if process is still running
      if (existingPid != null && _isProcessRunning(existingPid)) {
        return false;
      }
      
      // Stale PID file, remove it
      _pidFile!.deleteSync();
    }
    
    // Write our PID
    _pid = Pid.current;
    _pidFile!.writeAsStringSync(_pid.toString());
    
    return true;
  }
  
  /// Releases the PID file.
  void release() {
    _pidFile?.deleteSync();
    _pidFile = null;
    _pid = null;
  }
  
  bool _isProcessRunning(int pid) {
    try {
      // Use kill with signal 0 to check if process exists
      Process.runSync('kill', ['-0', pid.toString()]);
      return true;
    } catch (_) {
      return false;
    }
  }
  
  int? get pid => _pid;
}

class Pid {
  static int get current {
    // Get PID using bash
    try {
      final result = Process.runSync('bash', ['-c', r'echo $PPID']);
      return int.tryParse(result.stdout.toString().trim()) ?? -1;
    } catch (_) {
      return -1;
    }
  }
}