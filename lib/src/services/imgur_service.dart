import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

class ImgurService {
  static const String _uploadUrl = 'https://api.imgur.com/3/image';
  static const String _clientId = 'YOUR_IMGUR_CLIENT_ID'; // Get from https://api.imgur.com/oauth2/addclient
  
  // Simple in-memory cache to avoid re-uploading same images
  final Map<String, String> _cache = {};
  
  /// Upload image to Imgur and return the direct URL
  Future<String?> uploadImage(Uint8List imageData, String key) async {
    // Check cache first
    if (_cache.containsKey(key)) {
      return _cache[key];
    }
    
    try {
      // Convert image data to base64
      final base64Image = base64Encode(imageData);
      
      // Upload to Imgur anonymously
      final response = await http.post(
        Uri.parse(_uploadUrl),
        headers: {
          'Authorization': 'Client-ID $_clientId',
        },
        body: {
          'image': base64Image,
          'type': 'base64',
        },
      );
      
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success'] == true) {
          final url = json['data']['link'];
          _cache[key] = url;
          return url;
        }
      }
      
      print('Imgur upload failed: ${response.statusCode}');
      return null;
    } catch (e) {
      print('Imgur upload error: $e');
      return null;
    }
  }
  
  /// Generate cache key from album name and artist
  String generateKey(String artist, String album) {
    final data = '$artist|$album'.toLowerCase();
    return md5.convert(utf8.encode(data)).toString();
  }
  
  /// Clear cache if needed
  void clearCache() {
    _cache.clear();
  }
  
  /// Get cache size
  int get cacheSize => _cache.length;
}