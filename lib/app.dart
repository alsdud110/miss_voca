import 'package:flutter/material.dart';

import 'data/content.dart';
import 'theme/tokens.dart';
import 'ui/home_screen.dart';
import 'ui/motion.dart';
import 'ui/pen.dart';
import 'ui/text_anim.dart';

class MissVocaApp extends StatelessWidget {
  const MissVocaApp({super.key, this.loader = Content.load});
  final Future<Content> Function() loader;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: '미스보카',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    // TODO(PART 2): 다크 모드 테마. 설정의 화면 모드(시스템·라이트·다크)와 연결한다.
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
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    if (widget.content.manifest.sample) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showAppToast(context, '예시 데이터로 보고 있어요');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(content: widget.content),
      const EmptyState(
        title: '오답노트가 비어 있어요',
        note: '틀린 문제가 생기면\n헷갈린 단어끼리 묶어서 모아 둘게요.',
      ),
      const EmptyState(
        title: '아직 성적이 없어요',
        note: '문제를 풀면 정답률과\n연속 학습일을 보여 드릴게요.',
      ),
      EmptyState(
        title: '설정',
        note:
            '광고 제거, 화면 모드, 출처 고지는 준비 중이에요.\n데이터 버전 ${widget.content.manifest.dataVersion}',
      ),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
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
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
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
