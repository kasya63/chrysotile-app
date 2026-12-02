import 'package:chrysotile_app/features/video/video_sources.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only Shorts are taken from the channel feed', () {
    const xml = '''
<feed>
 <entry><yt:videoId>abc</yt:videoId><title>Газ в Милютинку &amp; встреча</title>
  <link rel="alternate" href="https://www.youtube.com/shorts/abc"/>
  <published>2026-12-02T08:00:00+00:00</published>
  <media:thumbnail url="https://i.ytimg.com/vi/abc/hqdefault.jpg" width="480" height="360"/></entry>
 <entry><yt:videoId>long</yt:videoId><title>Длинное видео</title>
  <link rel="alternate" href="https://www.youtube.com/watch?v=long"/>
  <published>2026-12-01T08:00:00+00:00</published></entry>
</feed>''';
    final clips = parseShortsFeed(xml);
    expect(clips.length, 1);
    expect(clips.first.youtubeId, 'abc');
    expect(clips.first.title, 'Газ в Милютинку & встреча');
    expect(clips.first.posterUrl, contains('abc'));
    expect(clips.first.shareUrl, 'https://www.youtube.com/shorts/abc');
  });
}
