import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';

import 'theme/app_theme.dart';
import 'theme/theme_mode.dart';
import 'theme/tokens.dart';
import 'widgets/demo_label.dart';
import 'widgets/demo_layout.dart';
import 'widgets/phone_frame.dart';

/// Root widget of the EcoGarden demo: phone frame + Demo Control Panel,
/// with the router's screens inside the phone.
class EcoGardenApp extends ConsumerStatefulWidget {
  const EcoGardenApp({super.key, this.useGoogleFonts = true});

  /// False in widget tests, which have no network to fetch fonts.
  final bool useGoogleFonts;

  @override
  ConsumerState<EcoGardenApp> createState() => _EcoGardenAppState();
}

class _EcoGardenAppState extends ConsumerState<EcoGardenApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => setState(() {});

  bool _wantsDark(ThemeMode mode) => switch (mode) {
        ThemeMode.dark => true,
        ThemeMode.light => false,
        ThemeMode.system =>
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.dark,
      };

  /// Colors are read from [EcoColors] getters, so after a switch every
  /// element rebuilds, including const route widgets Flutter would skip.
  void _rebuildAll() {
    if (!mounted) return;
    void visit(Element e) {
      e.markNeedsBuild();
      e.visitChildren(visit);
    }

    (context as Element).visitChildren(visit);
  }

  @override
  Widget build(BuildContext context) {
    final dark = _wantsDark(ref.watch(themeModeProvider));
    if (dark != EcoColors.isDark) {
      EcoColors.use(dark: dark);
      WidgetsBinding.instance.addPostFrameCallback((_) => _rebuildAll());
    }
    final useGoogleFonts = widget.useGoogleFonts;
    return MaterialApp.router(
      title: 'EcoGarden 節能減碳花園',
      debugShowCheckedModeBanner: false,
      theme: buildEcoTheme(useGoogleFonts: useGoogleFonts),
      themeAnimationDuration: Duration.zero,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => EcoFontSwitch(
        useGoogleFonts: useGoogleFonts,
        child: Scaffold(
          backgroundColor: EcoColors.background,
          body: DemoLayout(
            phone: PhoneFrame(child: child ?? const SizedBox.shrink()),
            panel: const _PanelPlaceholder(),
          ),
        ),
      ),
    );
  }
}

/// Temporary panel until Task 16 builds the Demo Control Panel.
class _PanelPlaceholder extends StatelessWidget {
  const _PanelPlaceholder();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Demo 控制面板', style: text.titleLarge),
        const SizedBox(height: EcoSpacing.xs),
        Text('模擬時間 07:50（星期四）', style: text.bodySmall),
        const SizedBox(height: EcoSpacing.lg),
        const DemoLabel(text: '情境步驟製作中'),
        const SizedBox(height: EcoSpacing.xl),
        const ThemeToggle(),
      ],
    );
  }
}
