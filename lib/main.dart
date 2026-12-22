import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'youtube_rss_service.dart';

const List<String> _defaultChannelIds = [
  'UC_x5XG1OV2P6uZZ5FSM9Ttw', // Google for Developers
];

void main() {
  runApp(const YtFeedApp());
}

class YtFeedApp extends StatelessWidget {
  const YtFeedApp({super.key, this.feedLoader});

  final Future<List<VideoItem>> Function(List<String> channelIds)? feedLoader;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ytfeed',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: FeedPage(
        channelIds: _defaultChannelIds,
        feedLoader: feedLoader ?? YouTubeRssService.fetchAllFeeds,
      ),
    );
  }
}

class FeedPage extends StatefulWidget {
  const FeedPage({
    super.key,
    required this.channelIds,
    required this.feedLoader,
  });

  final List<String> channelIds;
  final Future<List<VideoItem>> Function(List<String> channelIds) feedLoader;

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  late Future<List<VideoItem>> _videosFuture;

  @override
  void initState() {
    super.initState();
    _videosFuture = widget.feedLoader(widget.channelIds);
  }

  Future<void> _refresh() async {
    final future = widget.feedLoader(widget.channelIds);
    setState(() {
      _videosFuture = future;
    });
    await future;
  }

  Future<void> _copyVideoUrl(VideoItem video) async {
    await Clipboard.setData(ClipboardData(text: video.videoUrl));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied link for "${video.title}"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ytfeed'),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh feeds',
          ),
        ],
      ),
      body: FutureBuilder<List<VideoItem>>(
        future: _videosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Error loading feeds: ${snapshot.error}'),
              ),
            );
          }

          final videos = snapshot.data ?? const [];
          if (videos.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                children: const [
                  SizedBox(height: 160),
                  Center(child: Text('No videos found.')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: videos.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final video = videos[index];
                final date = video.publishedAt
                    .toLocal()
                    .toIso8601String()
                    .split('T')
                    .first;
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _copyVideoUrl(video),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (video.thumbnailUrl.isNotEmpty)
                          AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Image.network(
                              video.thumbnailUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Center(
                                child: Icon(Icons.broken_image_outlined),
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                video.title,
                                style: Theme.of(context).textTheme.titleMedium,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${video.channelName} • $date',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
