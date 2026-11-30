import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:energy_blast/core/providers/locale_provider.dart';
import 'package:energy_blast/core/providers/settings_provider.dart';
import 'package:energy_blast/core/services/rewarded_ad_manager.dart';
import 'package:energy_blast/core/services/interstitial_ad_manager.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    // 1. Configure test device IDs to prevent AdMob account bans during testing.
    // Replace this ID with your physical device ID (found in logcat).
    RequestConfiguration requestConfiguration = RequestConfiguration(
      testDeviceIds: ['14DA567EA39B24EE4A84000B2349B825'], // SM A125U1
    );
    MobileAds.instance.updateRequestConfiguration(requestConfiguration);

    // 2. Initialize the AdMob SDK
    await MobileAds.instance.initialize();

    // 3. Initialize your ad managers
    await RewardedAdManager.initialize();
    InterstitialAdManager.loadAd();
  }

  final prefs = await SharedPreferences.getInstance();

  final String? savedCode = prefs.getString('app_locale');
  final Locale initialLocale =
  (savedCode != null && savedCode.isNotEmpty) ? Locale(savedCode) : const Locale('en');

  final bool initialSound = prefs.getBool('sound_on') ?? true;
  final bool initialVibration = prefs.getBool('vibration_on') ?? true;

  runApp(
    ProviderScope(
      overrides: [
        initialLocaleProvider.overrideWithValue(initialLocale),
        initialSettingsProvider.overrideWithValue(
          SettingsState(isSoundOn: initialSound, isVibrationOn: initialVibration),
        ),
      ],
      child: const EnergyBlastApp(),
    ),
  );
}