import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 답 고를 때 진동(D39). 설정 탭에서 끌 수 있다(D40).
final hapticsOn = ValueNotifier<bool>(true);

const _hapticsKey = 'haptics';

Future<void> loadPrefs() async => hapticsOn.value =
    (await SharedPreferences.getInstance()).getBool(_hapticsKey) ?? true;

Future<void> setHaptics(bool on) async {
  hapticsOn.value = on;
  await (await SharedPreferences.getInstance()).setBool(_hapticsKey, on);
}
