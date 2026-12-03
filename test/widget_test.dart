import 'package:chengpian/app/app.dart';
import 'package:chengpian/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('启动页展示成篇与口号，没有 AppBar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const SplashView(),
      ),
    );
    expect(find.text('成篇'), findsOneWidget);
    expect(find.text('让表达自然成篇'), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
  });
}
