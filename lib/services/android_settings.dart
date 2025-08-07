import 'dart:io';
import 'package:android_intent_plus/android_intent.dart';


Future<void> openExactAlarmSettings() async {
  if (!Platform.isAndroid) return;

  final intent = AndroidIntent(
    action: 'android.settings.REQUEST_SCHEDULE_EXACT_ALARM',
  );

  try {
    await intent.launch();
  } catch (e) {
    final fallback = AndroidIntent(
      action: 'android.settings.APPLICATION_DETAILS_SETTINGS',
      data: 'package:com.example.wetry', // <- replace with your app id
    );
    await fallback.launch();
  }
}
