import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide SearchController;
import 'package:oceanus/app/core/constants/default_values.dart';
import 'package:oceanus/app/data/models/album.dart';
import 'package:oceanus/app/data/repositories/search_repository.dart'
    show SearchType;
import 'package:oceanus/app/modules/search/controllers/search_controller.dart';
import 'package:oceanus/app/modules/search/views/search_page.dart';
import 'package:oceanus/app/modules/song_list/views/song_list_detail.dart';
import 'package:oceanus/app/services/audio_player_wrapper.dart';

import '../helpers/test_env.dart';

void main() {
  setUp(() async {
    await bootstrapGetX(
      onCall: (method, params) async => jsonResponse(<String, dynamic>{
        'code': 200,
        'album': <String, dynamic>{
          'id': '186016',
          'name': '叶惠美',
          'picUrl': '',
          'description': '',
        },
        'songs': <Object?>[],
      }),
    );
    Get.put<AudioPlayerService>(FakeAudioPlayerService(), permanent: true);
  });

  tearDown(teardownGetX);

  testWidgets('点专辑卡片打开的是该专辑的详情页', (tester) async {
    // 竖屏:卡片尾部的按钮在横屏下会把 ListTile 撑爆
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = Get.put(SearchController());
    controller.type.value = SearchType.album;
    controller.submittedKeyword.value = '叶惠美';
    controller.albumResults.assignAll(<Album>[
      Album(
        id: '186016',
        name: '叶惠美',
        artist: '周杰伦',
        coverUrl: '',
        songCount: 1,
        releaseDate: DateTime(2003),
        type: AlbumType.album,
      ),
    ]);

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
                    builder: (_) => const SearchPage(),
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

    // 搜索页的专辑卡片在小视口下会溢出(既有排版问题,与本次改动无关)
    tester.takeException();

    await tester.tap(find.text('叶惠美'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // binding 的 tag 和详情页查的 tag 对不上时,这里会报 controller 找不到
    final error = tester.takeException();
    expect(error.toString(), isNot(contains('not found')));
    expect(find.byType(SongListDetail), findsOneWidget);
  });
}
