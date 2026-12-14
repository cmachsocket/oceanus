import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart' show ProcessingState;
import 'package:material_ui/material_ui.dart';
import 'package:oceanus/app/core/constants/default_values.dart';
import 'package:oceanus/app/data/models/snapshot.dart';
import 'package:oceanus/app/data/models/song.dart';
import 'package:oceanus/app/modules/artist/views/artist_detail.dart';
import 'package:oceanus/app/modules/player/controllers/lyrics_controller.dart';
import 'package:oceanus/app/modules/player/controllers/player_controller.dart';
import 'package:oceanus/app/modules/player/views/player.dart';
import 'package:oceanus/app/modules/playlist/controllers/play_list_controller.dart';
import 'package:oceanus/app/modules/song_list/views/song_list_detail.dart';
import 'package:oceanus/app/services/audio_player_wrapper.dart';

import '../helpers/test_env.dart';

/// 记录收发路由次数,用来断言导航落在哪个 navigator
class _RouteCounter extends NavigatorObserver {
  int pushes = 0;
  int pops = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushes++;
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pops++;
  }
}

void main() {
  late FakeAudioPlayerService audio;

  const song = Song(
    id: '1',
    title: '晴天',
    artist: '周杰伦',
    artistId: '6452',
    album: '叶惠美',
    albumId: '186016',
    coverUrl: '',
    duration: Duration(seconds: 10),
  );

  setUp(() async {
    await bootstrapGetX();
    audio = FakeAudioPlayerService();
    Get.put<AudioPlayerService>(audio, permanent: true);
    Get.put<PlayerController>(
      PlayerController(),
      tag: DefaultValues.playerControllerTag,
      permanent: true,
    );
    Get.put<PlayListController>(
      PlayListController(),
      tag: DefaultValues.playlistControllerTag,
      permanent: true,
    );
    Get.put<LyricsController>(LyricsController(), permanent: true);
  });

  tearDown(teardownGetX);

  void show(Song? s) {
    audio.snapshot.value = PlaybackSnapshot(
      isPlaying: false,
      processingState: ProcessingState.idle,
      position: Duration.zero,
      bufferedPosition: Duration.zero,
      currentSong: s,
      queue: const [],
      currentIndex: s == null ? -1 : 0,
      playOrder: PlayOrder.sequential,
      isCurrentSongLiked: false,
    );
  }

  testWidgets('全屏播放页的艺人 / 专辑都是可点的链接', (tester) async {
    show(song);

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: Get.key,
        home: Scaffold(body: Player()),
      ),
    );
    await tester.pump();

    expect(find.text('晴天'), findsOneWidget);
    expect(find.text('周杰伦'), findsOneWidget);
    expect(find.text('叶惠美'), findsOneWidget);
    expect(find.byType(TextButton), findsNWidgets(2));
  });

  testWidgets('没有当前歌曲时播放页不渲染链接', (tester) async {
    show(null);

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: Get.key,
        home: Scaffold(body: Player()),
      ),
    );
    await tester.pump();

    expect(find.text('未在播放'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('点艺人:先关掉播放页,再把艺人详情推进 shell', (tester) async {
    show(song);
    final rootObserver = _RouteCounter();
    final nestedObserver = _RouteCounter();

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: Get.key,
        navigatorObservers: [rootObserver],
        home: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: Navigator(
                  key: Get.nestedKey(DefaultValues.shellNavigatorId),
                  observers: [nestedObserver],
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (_) => const Text('shell'),
                  ),
                ),
              ),
              const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    // 全屏播放页挂在根 navigator 上(和底部播放器打开它的方式一致)
    Get.to(() => Player());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('周杰伦'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(rootObserver.pops, 1);
    expect(nestedObserver.pushes, 2); // 初始 '/' + 艺人详情
    expect(find.byType(ArtistDetail), findsOneWidget);
  });

  testWidgets('点专辑:先关掉播放页,再把专辑详情推进 shell', (tester) async {
    show(song);
    final rootObserver = _RouteCounter();
    final nestedObserver = _RouteCounter();

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: Get.key,
        navigatorObservers: [rootObserver],
        home: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: Navigator(
                  key: Get.nestedKey(DefaultValues.shellNavigatorId),
                  observers: [nestedObserver],
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (_) => const Text('shell'),
                  ),
                ),
              ),
              const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    Get.to(() => Player());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('叶惠美'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(rootObserver.pops, 1);
    expect(nestedObserver.pushes, 2); // 初始 '/' + 专辑详情
    expect(find.byType(SongListDetail), findsOneWidget);
  });
}
