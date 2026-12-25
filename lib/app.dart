import 'package:flutter/material.dart';

import 'data/prefs.dart';
import 'data/content.dart';
import 'data/stats.dart';
import 'data/wrong_notes.dart';
import 'theme/tokens.dart';
import 'ui/home_screen.dart';
import 'ui/motion.dart';
import 'ui/nav.dart';
import 'ui/pen.dart';
import 'ui/report_screen.dart';
import 'ui/settings_screen.dart';
import 'ui/text_anim.dart';
import 'ui/wrong_notes_screen.dart';

class MissVocaApp extends StatelessWidget {
  const MissVocaApp({super.key, this.loader = Content.load});
  final Future<Content> Function() loader;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: '미스보카',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    // TODO(PART 2): 다크 모드 테마. 설정의 화면 모드(시스템·라이트·다크)와 연결한다.
    // 아이패드처럼 넓은 화면에서는 시험지 한 장 폭으로 가운데에 둔다.
    // 기기 글자 크기는 따르되 1.3배까지만. 그 이상은 시험지 레이아웃이 깨진다.
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: ColoredBox(
        color: Palette.paper,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: child,
          ),
        ),
      ),
    ),
    home: _Boot(loader: loader),
  );
}

class _Boot extends StatefulWidget {
  const _Boot({required this.loader});
  final Future<Content> Function() loader;

  @override
  State<_Boot> createState() => _BootState();
}

class _BootState extends State<_Boot> {
  late final Future<Content> _content = widget.loader();

  @override
  Widget build(BuildContext context) => FutureBuilder<Content>(
    future: _content,
    builder: (context, snap) {
      if (snap.hasError) {
        // 사용자에게는 일반 문구만, 상세는 로그로.
        debugPrint('content load failed: ${snap.error}');
        return const Scaffold(
          body: EmptyState(
            title: '문제를 불러오지 못했어요',
            note: '앱을 다시 열어 주세요. 계속되면 앱을 업데이트해 주세요.',
          ),
        );
      }
      if (!snap.hasData) {
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LinearSpinner(size: 28, color: Palette.redPen),
                const SizedBox(height: Gap.m),
                ShimmerText(
                  '시험지를 나눠 주는 중',
                  style: AppText.caption.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
        );
      }
      return HomeShell(content: snap.data!);
    },
  );
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.content});
  final Content content;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _notes = WrongNotes()..load();
  final _stats = Stats()..load();

  @override
  void initState() {
    super.initState();
    homeTab.value = 0;
    loadPrefs();
    homeTab.addListener(_onTab);
    if (widget.content.manifest.sample) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showAppToast(context, '예시 데이터로 보고 있어요');
      });
    }
  }

  void _onTab() => setState(() {});

  @override
  void dispose() {
    homeTab.removeListener(_onTab);
    _notes.dispose();
    _stats.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(content: widget.content, notes: _notes, stats: _stats),
      WrongNotesScreen(content: widget.content, notes: _notes, stats: _stats),
      ReportScreen(stats: _stats),
      SettingsScreen(content: widget.content, notes: _notes, stats: _stats),
    ];
    return Scaffold(
      body: IndexedStack(index: homeTab.value, children: pages),
      bottomNavigationBar: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Palette.ink, width: 1.5)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: Palette.paper,
            indicatorColor: Colors.transparent,
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            height: 64,
            labelTextStyle: WidgetStateProperty.resolveWith(
              (s) => AppText.label.copyWith(
                fontSize: 12,
                color: s.contains(WidgetState.selected)
                    ? Palette.ink
                    : Palette.faded,
              ),
            ),
            iconTheme: WidgetStateProperty.resolveWith(
              (s) => IconThemeData(
                color: s.contains(WidgetState.selected)
                    ? Palette.redPen
                    : Palette.faded,
              ),
            ),
          ),
          child: NavigationBar(
            selectedIndex: homeTab.value,
            onDestinationSelected: (i) => homeTab.value = i,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.edit_note_outlined),
                selectedIcon: Icon(Icons.edit_note),
                label: '홈',
              ),
              NavigationDestination(
                icon: Icon(Icons.bookmark_border),
                selectedIcon: Icon(Icons.bookmark),
                label: '오답노트',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights),
                label: '성적표',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: '설정',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
