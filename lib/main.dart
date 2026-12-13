import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/auth_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseAvailable = true;
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
    // Firebase AI Logic requires App Check. Without a site key Gemini calls
    // fail and the app answers from the offline fallback.
    const siteKey = String.fromEnvironment('RECAPTCHA_SITE_KEY');
    if (siteKey.isNotEmpty) {
      await FirebaseAppCheck.instance
          .activate(providerWeb: ReCaptchaV3Provider(siteKey));
    }
  } catch (e) {
    // No config or no network: the whole day still runs offline.
    debugPrint('Firebase unavailable, using offline mode: $e');
    firebaseAvailable = false;
  }
  runApp(ProviderScope(
    overrides: [firebaseAvailableProvider.overrideWithValue(firebaseAvailable)],
    child: const EcoGardenApp(),
  ));
}
