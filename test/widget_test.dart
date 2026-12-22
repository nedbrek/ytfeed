import 'package:flutter_test/flutter_test.dart';
import 'package:ytfeed/main.dart';
import 'package:ytfeed/youtube_rss_service.dart';

void main() {
  test('parseFeedXml parses videos and filters out Shorts', () {
    const sampleXml = '''
<feed xmlns:yt="http://www.youtube.com/xml/schemas/2015"
      xmlns:media="http://search.yahoo.com/mrss/">
  <entry>
    <yt:videoId>abc123</yt:videoId>
    <title>Regular Video</title>
    <link rel="alternate" href="https://www.youtube.com/watch?v=abc123"/>
    <author><name>Test Channel</name></author>
    <published>2026-12-20T12:00:00+00:00</published>
    <media:group>
      <media:thumbnail url=""/>
    </media:group>
  </entry>
  <entry>
    <yt:videoId>short1</yt:videoId>
    <title>Short Video</title>
    <link rel="alternate" href="https://www.youtube.com/shorts/short1"/>
    <author><name>Test Channel</name></author>
    <published>2026-12-21T12:00:00+00:00</published>
    <media:group>
      <media:thumbnail url=""/>
    </media:group>
  </entry>
</feed>
''';

    final videos = YouTubeRssService.parseFeedXml(sampleXml);
    expect(videos, hasLength(1));
    expect(videos.first.id, 'abc123');
    expect(videos.first.title, 'Regular Video');
    expect(videos.first.channelName, 'Test Channel');
  });

  testWidgets('YtFeedApp renders loaded video items', (tester) async {
    await tester.pumpWidget(
      YtFeedApp(
        feedLoader: (_) async => [
          VideoItem(
            id: 'abc123',
            title: 'Sample Video Title',
            channelName: 'Sample Channel',
            thumbnailUrl: '',
            videoUrl: 'https://www.youtube.com/watch?v=abc123',
            publishedAt: DateTime.utc(2026, 12, 20),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ytfeed'), findsOneWidget);
    expect(find.text('Sample Video Title'), findsOneWidget);
    expect(find.textContaining('Sample Channel'), findsOneWidget);
  });
}
