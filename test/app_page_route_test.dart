import 'package:chatfront/uikit/theme/app_page_transitions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 全局页面转场主题：新页从右侧滑入，被覆盖页左移退让。
const PageTransitionsTheme _appTheme = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: AppSlidePageTransitionsBuilder(),
    TargetPlatform.iOS: AppSlidePageTransitionsBuilder(),
    TargetPlatform.linux: AppSlidePageTransitionsBuilder(),
    TargetPlatform.macOS: AppSlidePageTransitionsBuilder(),
    TargetPlatform.windows: AppSlidePageTransitionsBuilder(),
    TargetPlatform.fuchsia: AppSlidePageTransitionsBuilder(),
  },
);

const ValueKey<String> _firstKey = ValueKey('first-page');
const ValueKey<String> _secondKey = ValueKey('second-page');

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true, pageTransitionsTheme: _appTheme),
        home: Scaffold(
          key: _firstKey,
          body: Center(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(key: _secondKey),
                  ),
                ),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('二级页从右侧滑入且旧页左移退让', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    final width = tester.getSize(find.byKey(_secondKey)).width;
    final secondMid = tester.getTopLeft(find.byKey(_secondKey)).dx;
    final firstMid = tester.getTopLeft(find.byKey(_firstKey)).dx;
    expect(secondMid, greaterThan(0));
    expect(secondMid, lessThan(width));
    expect(firstMid, lessThan(0));

    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.getTopLeft(find.byKey(_secondKey)).dx, 0);
  });

  testWidgets('返回时二级页向右滑出', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(_secondKey)).dx, 0);

    Navigator.of(tester.element(find.byKey(_secondKey))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(tester.getTopLeft(find.byKey(_secondKey)).dx, greaterThan(0));

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(_secondKey), findsNothing);
  });
}
