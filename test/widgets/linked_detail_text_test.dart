import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:oceanus/app/core/constants/default_values.dart';
import 'package:oceanus/app/data/models/song.dart';
import 'package:oceanus/app/widgets/linked_detail_text.dart';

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
  Widget wrap(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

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

  group('有 id', () {
    testWidgets('艺人 / 专辑都是可点的按钮', (tester) async {
      await tester.pumpWidget(wrap(const LinkedDetailText(song: song)));

      expect(find.text('周杰伦'), findsOneWidget);
      expect(find.text('叶惠美'), findsOneWidget);
      expect(find.byType(TextButton), findsNWidgets(2));
    });

    testWidgets('中间的连接符也在', (tester) async {
      await tester.pumpWidget(wrap(const LinkedDetailText(song: song)));

      expect(find.text('-'), findsOneWidget);
    });
  });

  group('没有 id', () {
    testWidgets('艺人缺 id 时降级成只读文本,专辑仍可点', (tester) async {
      const noArtistId = Song(
        id: '1',
        title: '晴天',
        artist: '周杰伦',
        album: '叶惠美',
        albumId: '186016',
        coverUrl: '',
        duration: Duration(seconds: 10),
      );

      await tester.pumpWidget(wrap(const LinkedDetailText(song: noArtistId)));

      expect(find.text('周杰伦'), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('艺人名为空时显示"未知艺人"', (tester) async {
      const anonymous = Song(
        id: '1',
        title: '晴天',
        artist: '',
        album: '叶惠美',
        albumId: '186016',
        coverUrl: '',
        duration: Duration(seconds: 10),
      );

      await tester.pumpWidget(wrap(const LinkedDetailText(song: anonymous)));

      expect(find.text('未知艺人'), findsOneWidget);
    });

    testWidgets('专辑名为空时显示"未知专辑"', (tester) async {
      const anonymous = Song(
        id: '1',
        title: '晴天',
        artist: '周杰伦',
        artistId: '6452',
        album: '',
        coverUrl: '',
        duration: Duration(seconds: 10),
      );

      await tester.pumpWidget(wrap(const LinkedDetailText(song: anonymous)));

      expect(find.text('未知专辑'), findsOneWidget);
    });

    testWidgets('两个 id 都缺时没有按钮', (tester) async {
      const bare = Song(
        id: '1',
        title: '晴天',
        artist: '',
        album: '',
        coverUrl: '',
        duration: Duration(seconds: 10),
      );

      await tester.pumpWidget(wrap(const LinkedDetailText(song: bare)));

      expect(find.byType(TextButton), findsNothing);
      expect(find.text('未知艺人'), findsOneWidget);
      expect(find.text('未知专辑'), findsOneWidget);
    });
  });

  group('backFirst', () {
    testWidgets('先关掉根 navigator 上的全屏页,再把详情页推进 shell', (tester) async {
      final rootObserver = _RouteCounter();
      final nestedObserver = _RouteCounter();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: Get.key,
          navigatorObservers: [rootObserver],
          home: Scaffold(
            body: Navigator(
              key: Get.nestedKey(DefaultValues.shellNavigatorId),
              observers: [nestedObserver],
              onGenerateRoute: (_) =>
                  MaterialPageRoute<void>(builder: (_) => const Text('shell')),
            ),
          ),
        ),
      );

      // 模拟挂在根 navigator 上的全屏播放页
      Get.to(
        () => const Scaffold(
          body: Center(child: LinkedDetailText(song: song, backFirst: true)),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('周杰伦'));

      expect(rootObserver.pops, 1);
      expect(nestedObserver.pushes, 2);
    });
  });
}
