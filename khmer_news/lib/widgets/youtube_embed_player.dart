import 'package:flutter/material.dart';
import 'youtube_embed_stub.dart'
    if (dart.library.js_interop) 'youtube_embed_web.dart' as impl;

String? extractYouTubeId(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return null;

  if (uri.host.contains('youtu.be') && uri.pathSegments.isNotEmpty) {
    return uri.pathSegments.first;
  }
  if (uri.host.contains('youtube.com')) {
    final v = uri.queryParameters['v'];
    if (v != null && v.isNotEmpty) return v;
    if (uri.pathSegments.length >= 2 &&
        (uri.pathSegments.first == 'shorts' ||
            uri.pathSegments.first == 'embed')) {
      return uri.pathSegments[1];
    }
  }
  return null;
}

class YouTubeEmbedPlayer extends StatelessWidget {
  final String videoId;

  const YouTubeEmbedPlayer({super.key, required this.videoId});

  @override
  Widget build(BuildContext context) {
    return impl.buildYouTubeEmbed(videoId);
  }
}
