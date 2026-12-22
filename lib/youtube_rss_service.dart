import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

class VideoItem {
  final String id;
  final String title;
  final String channelName;
  final String thumbnailUrl;
  final String videoUrl;
  final DateTime publishedAt;

  VideoItem({
    required this.id,
    required this.title,
    required this.channelName,
    required this.thumbnailUrl,
    required this.videoUrl,
    required this.publishedAt,
  });
}

class YouTubeRssService {
  static Future<List<VideoItem>> fetchAllFeeds(List<String> channelIds) async {
    // Fetch all channel feeds concurrently
    final futures = channelIds.map(_fetchSingleFeed);
    final results = await Future.wait(futures);

    // Flatten into a single list and sort newest first
    final allVideos = results.expand((videos) => videos).toList();
    allVideos.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return allVideos;
  }

  static Future<List<VideoItem>> _fetchSingleFeed(String channelId) async {
    final url = Uri.https(
      'www.youtube.com',
      '/feeds/videos.xml',
      {'channel_id': channelId},
    );
    try {
      final response = await http.get(url);
      if (response.statusCode != 200) {
        debugPrint(
          'Failed to fetch feed for $channelId: HTTP ${response.statusCode}',
        );
        return [];
      }

      return parseFeedXml(response.body);
    } catch (e) {
      debugPrint('Error fetching feed for $channelId: $e');
      return []; // Fail gracefully if one channel feed errors out
    }
  }

  static List<VideoItem> parseFeedXml(String xmlBody) {
    final document = XmlDocument.parse(xmlBody);
    final entries = document.findAllElements('entry');
    final List<VideoItem> videos = [];

    for (final entry in entries) {
      final linkElement = entry.findElements('link').first;
      final videoUrl = linkElement.getAttribute('href') ?? '';

      // Skip YouTube Shorts
      if (videoUrl.contains('/shorts/')) continue;

      final videoId = entry.findElements('yt:videoId').first.innerText;
      final title = entry.findElements('title').first.innerText;
      final channelName = entry
          .findElements('author')
          .first
          .findElements('name')
          .first
          .innerText;
      final publishedStr = entry.findElements('published').first.innerText;

      // Extract thumbnail from media:group -> media:thumbnail
      final mediaGroup = entry.findElements('media:group').first;
      final thumbnailUrl =
          mediaGroup.findElements('media:thumbnail').first.getAttribute('url') ??
              '';

      videos.add(
        VideoItem(
          id: videoId,
          title: title,
          channelName: channelName,
          thumbnailUrl: thumbnailUrl,
          videoUrl: videoUrl,
          publishedAt: DateTime.parse(publishedStr),
        ),
      );
    }
    return videos;
  }
}
