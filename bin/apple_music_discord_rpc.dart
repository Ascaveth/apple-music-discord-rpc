import 'dart:io';
import '../lib/main.dart' as app;

void main(List<String> args) {
  // Check if running in background mode
  if (args.contains('--background') || args.contains('-d')) {
    // Daemonize the process - redirect stdout/stderr to /dev/null
    _daemonize();
  }
  
  // Run the main application
  app.main();
}

void _daemonize() {
  // Redirect to /dev/null - can't actually close stdin
  // Just continue with the process, stdout/stderr will be redirected
  // by the LaunchAgent configuration
  Directory.current = '/';
}