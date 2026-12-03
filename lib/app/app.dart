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
    return const Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _InkMark(size: 128),
              SizedBox(height: 28),
              Text(
                '成篇',
                style: TextStyle(
                  fontFamily: AppTheme.wenKai,
                  fontSize: 28,
                  height: 1.2,
                  color: AppColors.ink,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '让表达自然成篇',
                style: TextStyle(
                  fontFamily: AppTheme.wenKai,
                  fontSize: 15,
                  height: 1.5,
                  color: AppColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InkMark extends StatelessWidget {
  const _InkMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/icon/chengpian-ink.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
