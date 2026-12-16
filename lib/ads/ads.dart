import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// 광고(문서 02 5절, D33·D36). 결과 화면·문제 화면 배너 + 퀴즈 2번 끝낼 때마다 결과 직전 전면 광고 1번.
/// 풀이 도중 전면 광고는 내지 않는다. 문제 화면 배너는 선택지·버튼과 먼 맨 위에만 둔다(실수 클릭 방지).
abstract final class Ads {
  /// main()에서 켠다. 테스트에서는 꺼져 있어 플러그인을 부르지 않는다.
  static bool enabled = false;

  static const interstitialEvery = 2;
  static int _finished = 0; // shortcut: 앱을 다시 켜면 0부터 센다. 빈도를 엄격히 지켜야 하면 저장한다.
  static InterstitialAd? _interstitial;

  // 실제 광고 단위는 출시(release) 빌드에서만 쓴다. 개발 중 실제 광고를 띄우면 AdMob 계정이 정지될 수 있어
  // debug·profile에서는 Google 공식 테스트 ID를 쓴다.
  static final _bannerId = kReleaseMode
      ? (Platform.isIOS
            ? 'ca-app-pub-7446781962805745/9964025353'
            : 'ca-app-pub-7446781962805745/3781760384')
      : (Platform.isIOS
            ? 'ca-app-pub-3940256099942544/2934735716'
            : 'ca-app-pub-3940256099942544/6300978111');
  static final _interstitialId = kReleaseMode
      ? (Platform.isIOS
            ? 'ca-app-pub-7446781962805745/7337862019'
            : 'ca-app-pub-7446781962805745/4917768147')
      : (Platform.isIOS
            ? 'ca-app-pub-3940256099942544/4411468910'
            : 'ca-app-pub-3940256099942544/1033173712');

  // 고등학생도 쓰므로 맞춤 광고를 끄고 광고 등급을 PG로 제한한다.
  static const _request = AdRequest(nonPersonalizedAds: true);

  static Future<void> init() async {
    await MobileAds.instance.initialize();
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg),
    );
    enabled = true;
    _loadInterstitial();
  }

  static void _loadInterstitial() => InterstitialAd.load(
    adUnitId: _interstitialId,
    request: _request,
    adLoadCallback: InterstitialAdLoadCallback(
      onAdLoaded: (ad) => _interstitial = ad,
      onAdFailedToLoad: (e) => debugPrint('interstitial failed: $e'),
    ),
  );

  /// 퀴즈를 끝내고 결과 화면으로 가기 직전에 부른다. 광고를 띄웠으면 닫힐 때까지 기다린다.
  static Future<void> onQuizFinished() async {
    if (!enabled) return;
    _finished++;
    final ad = _interstitial;
    if (_finished % interstitialEvery != 0 || ad == null) return;
    _interstitial = null;
    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        closed.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, e) {
        ad.dispose();
        closed.complete();
      },
    );
    await ad.show();
    await closed.future;
    _loadInterstitial();
  }
}

/// 배너(결과 화면 아래, 문제 화면 위). 광고가 꺼져 있거나 못 불러오면 자리를 차지하지 않는다.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (!Ads.enabled) return;
    _ad = BannerAd(
      adUnitId: Ads._bannerId,
      size: AdSize.banner,
      request: Ads._request,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, e) => ad.dispose(),
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => !_loaded
      ? const SizedBox.shrink()
      : SizedBox(
          width: _ad!.size.width.toDouble(),
          height: _ad!.size.height.toDouble(),
          child: AdWidget(ad: _ad!),
        );
}
