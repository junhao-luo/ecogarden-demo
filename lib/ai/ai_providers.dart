import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_service.dart';
import 'ai_service.dart';
import 'gemini_ai_service.dart';
import 'offline_ai_service.dart';
import 'resilient_ai_service.dart';

/// AI 模式：即時 Gemini／離線 (Demo Control Panel switch).
class AiModeNotifier extends Notifier<AiMode> {
  @override
  AiMode build() => AiMode.live;

  void set(AiMode mode) => state = mode;
}

final aiModeProvider =
    NotifierProvider<AiModeNotifier, AiMode>(AiModeNotifier.new);

final offlineAiProvider = Provider<OfflineAiService>((_) => OfflineAiService());

/// Offline when the switch says so or Firebase is unavailable; otherwise
/// Gemini with the offline answers as an 8 s fallback.
final aiServiceProvider = Provider<AiService>((ref) {
  final offline = ref.watch(offlineAiProvider);
  if (ref.watch(aiModeProvider) == AiMode.offline ||
      !ref.watch(firebaseAvailableProvider)) {
    return offline;
  }
  return ResilientAiService(GeminiAiService(), offline);
});
