import 'package:chatfront/features/shell/widget/shell_navigation.dart';
import 'package:chatfront/uikit/theme/app_color_set.dart';
import 'package:chatfront/uikit/theme/app_theme.dart';
import 'package:chatfront/uikit/theme/app_theme_scope.dart';
import 'package:chatfront/uikit/widgets/app_avatar.dart';
import 'package:chatfront/uikit/widgets/app_network_image.dart';
import 'package:chatfront/uikit/widgets/app_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return AppThemeScope(
    theme: const AppLightTheme(),
    child: MaterialApp(home: Scaffold(body: child)),
  );
}

void main() {
  group('P7 uikit 基础组件', () {
    testWidgets('AppAvatar 支持自定义直径且不改变默认尺寸行为', (tester) async {
      await tester.pumpWidget(
        _wrap(const AppAvatar(initial: 'A', diameter: 82)),
      );
      expect(tester.getSize(find.byType(AppAvatar)), const Size(82, 82));

      await tester.pumpWidget(_wrap(const AppAvatar(initial: 'A')));
      expect(tester.getSize(find.byType(AppAvatar)), const Size(40, 40));
    });

    test('ShellNavigationData 仅在游戏 Tab 开启暗色模式', () {
      expect(ShellNavigationData(index: 1, items: const []).dark, isTrue);
      expect(ShellNavigationData(index: 0, items: const []).dark, isFalse);
      expect(ShellNavigationData(index: 2, items: const []).dark, isFalse);
    });

    testWidgets('AppTabBar dark 模式渲染并回调正确索引', (tester) async {
      var tapped = -1;
      const light = AppLightTheme();
      await tester.pumpWidget(
        _wrap(
          AppTabBar(
            index: 1,
            dark: true,
            items: const [
              AppTabItem(icon: Icons.chat, label: '聊天'),
              AppTabItem(icon: Icons.gamepad, label: '游戏'),
            ],
            onTap: (i) => tapped = i,
          ),
        ),
      );

      final container = tester.widget<Container>(
        find
            .ancestor(of: find.text('游戏'), matching: find.byType(Container))
            .first,
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, light.color(AppColorSet.gameCardSurface));

      await tester.tap(find.text('聊天'));
      expect(tapped, 0);
    });

    testWidgets('AppNetworkImage 空地址时展示渐变兜底而不报错', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 120,
            height: 120,
            child: AppNetworkImage(imageUrl: null),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(AppNetworkImage), findsOneWidget);
    });
  });
}
