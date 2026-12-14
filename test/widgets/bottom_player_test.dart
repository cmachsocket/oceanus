import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart' show ProcessingState;
import 'package:material_ui/material_ui.dart';
import 'package:oceanus/app/core/constants/default_values.dart';
import 'package:oceanus/app/data/models/snapshot.dart';
import 'package:oceanus/app/data/models/song.dart';
import 'package:oceanus/app/modules/artist/views/artist_detail.dart';
import 'package:oceanus/app/modules/player/controllers/player_controller.dart';
import 'package:oceanus/app/modules/player/widgets/bottom_player.dart';
import 'package:oceanus/app/modules/song_list/views/song_list_detail.dart';
import 'package:oceanus/app/services/audio_player_wrapper.dart';

import '../helpers/test_env.dart';

void main() {
  late FakeAudioPlayerService audio;

  setUp(() async {
    await bootstrapGetX();
    audio = FakeAudioPlayerService();
    Get.put<AudioPlayerService>(audio, permanent: true);
    Get.put<PlayerController>(
      PlayerController(),
      tag: DefaultValues.playerControllerTag,
      permanent: true,
    );
  });

  tearDown(teardownGetX);

  Widget wrap() => const MaterialApp(home: Scaffold(body: BottomPlayer()));

  void show(Song? song) {
    audio.snapshot.value = PlaybackSnapshot(
      isPlaying: false,
      processingState: ProcessingState.idle,
      position: Duration.zero,
      bufferedPosition: Duration.zero,
      currentSong: song,
      queue: const [],
      currentIndex: song == null ? -1 : 0,
      playOrder: PlayOrder.sequential,
      isCurrentSongLiked: false,
    );
  }

  testWidgets('当前歌曲带 ID 时,艺人 / 专辑都是可点的链接', (tester) async {
    show(
      const Song(
        id: '1',
        title: '晴天',
        artist: '周杰伦',
        artistId: '6452',
        album: '叶惠美',
        albumId: '186016',
        coverUrl: '',
        duration: Duration(seconds: 10),
      ),
    );

    await tester.pumpWidget(wrap());

    expect(find.text('周杰伦'), findsOneWidget);
    expect(find.text('叶惠美'), findsOneWidget);
    expect(find.byType(TextButton), findsNWidgets(2));
  });

  testWidgets('没有当前歌曲时显示占位符', (tester) async {
    show(null);

    await tester.pumpWidget(wrap());

    expect(find.text('未在播放'), findsOneWidget);
    expect(find.text('-'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('点专辑能打开专辑详情页', (tester) async {
    show(
      const Song(
        id: '1',
        title: '晴天',
        artist: '周杰伦',
        artistId: '6452',
        album: '叶惠美',
        albumId: '186016',
        coverUrl: '',
        duration: Duration(seconds: 10),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: Get.key,
        home: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: Navigator(
                  key: Get.nestedKey(DefaultValues.shellNavigatorId),
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (_) => const Text('shell'),
                  ),
                ),
              ),
              const Expanded(child: BottomPlayer()),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('叶惠美'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.byType(SongListDetail), findsOneWidget);
  });

  testWidgets('点艺人能打开艺人详情页', (tester) async {
    show(
      const Song(
        id: '1',
        title: '晴天',
        artist: '周杰伦',
        artistId: '6452',
        album: '叶惠美',
        albumId: '186016',
        coverUrl: '',
        duration: Duration(seconds: 10),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: Get.key,
        home: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: Navigator(
                  key: Get.nestedKey(DefaultValues.shellNavigatorId),
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (_) => const Text('shell'),
                  ),
                ),
              ),
              const Expanded(child: BottomPlayer()),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('周杰伦'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.byType(ArtistDetail), findsOneWidget);
  });
}
