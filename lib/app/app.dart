import 'package:chengpian/app/shell.dart';
import 'package:chengpian/core/theme/app_colors.dart';
import 'package:chengpian/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class ChengPianApp extends StatelessWidget {
  const ChengPianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '成篇',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      themeMode: ThemeMode.light,
      home: const _SplashThenShell(),
    );
  }
}

class _SplashThenShell extends StatefulWidget {
  const _SplashThenShell();

  @override
  State<_SplashThenShell> createState() => _SplashThenShellState();
}

class _SplashThenShellState extends State<_SplashThenShell> {
  bool _showShell = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _showShell = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      switchInCurve: Curves.easeOut,
      child: _showShell ? const AppShell() : const SplashView(),
    );
  }
}

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: Padding(
        padding: EdgeInsets.fromLTRB(32, top + 120, 32, 48),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '成篇',
              style: TextStyle(
                fontFamily: AppTheme.wenKai,
                fontSize: 40,
                height: 1.2,
                color: AppColors.ink,
              ),
            ),
            SizedBox(height: 12),
            Text(
              '让表达自然成篇',
              style: TextStyle(
                fontFamily: AppTheme.wenKai,
                fontSize: 16,
                height: 1.5,
                color: AppColors.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
