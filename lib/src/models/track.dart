class Track {
  final String title;
  final String artist;
  final String? album;
  final String? albumArtUrl;
  final bool hasArtwork;
  final Duration duration;
  final Duration elapsed;
  
  const Track({
    required this.title,
    required this.artist,
    this.album,
    this.albumArtUrl,
    this.hasArtwork = false,
    required this.duration,
    required this.elapsed,
  });
  
  /// Format duration as MM:SS
  String get formattedElapsed => _formatDuration(elapsed);
  
  /// Format total duration as MM:SS
  String get formattedDuration => _formatDuration(duration);
  
  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
  
  /// Get progress bar representation
  String get progressBarString {
    final progress = duration.inSeconds > 0
        ? (elapsed.inSeconds / duration.inSeconds)
        : 0.0;
    
    const barLength = 21;
    final filledLength = (progress * barLength).round();
    final bar = '${'─' * filledLength}${' ' * (barLength - filledLength)}';
    
    return '$formattedElapsed $bar $formattedDuration';
  }
  
  @override
  String toString() => '$title - $artist';
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Track &&
        other.title == title &&
        other.artist == artist &&
        other.album == album;
  }
  
  @override
  int get hashCode => Object.hash(title, artist, album);
}