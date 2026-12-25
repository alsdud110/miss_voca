import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/content.dart';
import '../data/models.dart';
import '../data/prefs.dart';
import '../data/stats.dart';
import '../data/wrong_notes.dart';
import '../theme/tokens.dart';
import 'error_report.dart';
import 'motion.dart';

// docs/privacy/index.html을 GitHub Pages(main, /docs)로 게시한 주소.
const privacyPolicyUrl = 'https://alsdud110.github.io/miss_voca/privacy/';

/// 설정 탭(문서 02 2절).
// TODO(PART 2): 화면 모드(시스템·라이트·다크). TODO(PART 6): 광고 제거 구매·구매 복원.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.content,
    required this.notes,
    required this.stats,
  });
  final Content content;
  final WrongNotes notes;
  final Stats stats;

  /// 되돌릴 수 없으니 팝업으로 한 번 더 묻고 지운다.
  Future<void> _reset(
    BuildContext context,
    String what,
    Future<void> Function() clear,
  ) async {
    final ok = await showAppPopup<bool>(
      context,
      (c) => Padding(
        padding: const EdgeInsets.fromLTRB(Gap.l, Gap.l, Gap.l, Gap.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$what를 초기화할까요?', style: AppText.title),
            const SizedBox(height: Gap.s),
            Text('지운 기록은 되돌릴 수 없어요.', style: AppText.body),
            const SizedBox(height: Gap.l),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(c).pop(false),
                    child: const Text('취소'),
                  ),
                ),
                const SizedBox(width: Gap.s),
                Expanded(
                  child: FilledButton(
                    key: const Key('reset-confirm'),
                    onPressed: () => Navigator.of(c).pop(true),
                    child: const Text('초기화'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await clear();
    if (context.mounted) showAppSnack(context, '$what를 초기화했어요');
  }

  Future<void> _open(BuildContext context, Uri uri, String fallback) async {
    final ok = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    ).catchError((_) => false);
    if (!ok && context.mounted) showAppSnack(context, fallback);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(Gap.m, Gap.l, Gap.m, Gap.xxl),
      children: [
        Text('설정', style: AppText.title),
        const SizedBox(height: Gap.m),
        _Row(
          '문의하기',
          onTap: () => _open(
            context,
            Uri.parse(
              'mailto:$supportEmail?subject=${Uri.encodeComponent('[미스보카 문의]')}',
            ),
            '메일 앱을 열 수 없어요. $supportEmail 로 보내 주세요',
          ),
        ),
        _Row(
          '개인정보처리방침',
          onTap: () =>
              _open(context, Uri.parse(privacyPolicyUrl), '페이지를 열 수 없어요'),
        ),
        _Row(
          '오픈소스 라이선스',
          onTap: () =>
              showLicensePage(context: context, applicationName: '미스보카'),
        ),
        ValueListenableBuilder(
          valueListenable: hapticsOn,
          builder: (context, on, _) => _Row(
            '답을 고르면 진동',
            key: const Key('haptics-toggle'),
            trailing: Switch(value: on, onChanged: setHaptics),
            onTap: () => setHaptics(!on),
          ),
        ),
        const SizedBox(height: Gap.xl),
        Text('학습 기록', style: AppText.title),
        _Row(
          '오답노트 초기화',
          key: const Key('reset-notes'),
          onTap: () => _reset(context, '오답노트', notes.clear),
        ),
        _Row(
          '성적표 초기화',
          key: const Key('reset-stats'),
          onTap: () => _reset(context, '성적표', stats.clear),
        ),
        const SizedBox(height: Gap.xl),
        Text('출처', style: AppText.title),
        const SizedBox(height: Gap.s),
        // TODO(발음 기호 추가 시): CMUdict 출처·라이선스를 여기에 적는다(D14).
        Text(
          keepWords(
            '단어 뜻, 해설, 예문과 번역은 미스보카가 직접 썼습니다. '
            '글꼴은 네이버 나눔명조와 나눔손글씨 펜(SIL Open Font License 1.1)을 씁니다.',
          ),
          style: AppText.body,
        ),
        const SizedBox(height: Gap.xl),
        Text('버전', style: AppText.title),
        FutureBuilder(
          future: PackageInfo.fromPlatform(),
          builder: (context, snap) => _Row(
            '앱 버전',
            value: snap.hasData
                ? '${snap.data!.version} (${snap.data!.buildNumber})'
                : '',
          ),
        ),
        _Row('데이터 버전', value: content.manifest.dataVersion),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.label, {super.key, this.value, this.trailing, this.onTap});
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 52),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Palette.rule)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppText.body)),
          if (value != null) Text(value!, style: AppText.label),
          ?trailing,
          if (onTap != null && trailing == null)
            const Icon(Icons.chevron_right, color: Palette.faded),
        ],
      ),
    ),
  );
}
