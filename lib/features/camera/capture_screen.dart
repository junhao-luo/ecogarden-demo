import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../theme/tokens.dart';
import '../garden/garden_controller.dart';
import '../missions/progress.dart';
import '../verify/result_sheet.dart';
import '../verify/verify_controller.dart';
import 'photo_source.dart';

enum CaptureKind { stop, container, tumbler }

const _titles = {
  CaptureKind.stop: '拍攝公車站牌',
  CaptureKind.container: '拍攝環保餐具',
  CaptureKind.tumbler: '拍攝環保杯',
};
const _hints = {
  CaptureKind.stop: '請對準公車站牌完整拍攝',
  CaptureKind.container: '請讓餐盒完整入鏡',
  CaptureKind.tumbler: '請讓杯子完整入鏡',
};

/// Last bus-stop check, shown on the bus ride checklist.
class StopCheckNotifier extends Notifier<StopCheck?> {
  @override
  StopCheck? build() => null;

  void set(StopCheck? c) => state = c;
}

final stopCheckProvider =
    NotifierProvider<StopCheckNotifier, StopCheck?>(StopCheckNotifier.new);

/// In-app camera. One shutter button; there is no gallery or upload.
class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key, required this.kind, this.onDone});

  final CaptureKind kind;

  /// Called after the result sheet closes with whether the check passed.
  final void Function(bool passed)? onDone;

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen> {
  CameraController? _camera;
  String? _cameraError;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (ref.read(webcamEnabledProvider)) _openCamera();
  }

  Future<void> _openCamera() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) throw StateError('no camera');
      final cam = cams.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => cams.first);
      final c = CameraController(cam, ResolutionPreset.medium,
          enableAudio: false);
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() => _camera = c);
    } catch (e) {
      if (mounted) setState(() => _cameraError = '$e');
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  Future<void> _shoot() async {
    if (_busy) return;
    final sample = ref.read(pendingSampleProvider);
    final PhotoSource? source = sample != null
        ? SamplePhotoSource(sample)
        : (_camera != null ? WebcamPhotoSource(_camera!) : null);
    if (source == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('相機無法使用，請在 Demo 控制面板選擇範例照片')));
      return;
    }
    setState(() => _busy = true);
    var passed = false;
    Future<void> Function()? showResult;
    try {
      final jpeg = await source.capture();
      final vc = await ref.read(verifyControllerProvider.future);
      if (widget.kind == CaptureKind.stop) {
        final check = await vc.verifyStop(jpeg,
            sampleId: sample, here: ref.read(currentLocationProvider));
        ref.read(stopCheckProvider.notifier).set(check);
        passed = check.ok;
        showResult = () => showResultSheet(context,
            verdict: check.ok ? Verdict.pass : Verdict.reject,
            title: check.ok ? '站牌驗證通過' : '站牌不符',
            reason: check.reason);
      } else {
        final kind = widget.kind == CaptureKind.container
            ? ActionKind.container
            : ActionKind.tumbler;
        final r = await vc.verifyCup(kind, jpeg, sampleId: sample);
        passed = r.verdict == Verdict.pass;
        ref.invalidate(gardenControllerProvider);
        ref.invalidate(progressProvider);
        showResult = () => showResultSheet(context,
            verdict: r.verdict, points: r.points, reason: r.reason);
      }
    } finally {
      ref.read(pendingSampleProvider.notifier).set(null);
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    await showResult();
    widget.onDone?.call(passed);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sample = ref.watch(pendingSampleProvider);
    final now = ref.watch(clockProvider)();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp =
        '${now.year}/${two(now.month)}/${two(now.day)} ${two(now.hour)}:${two(now.minute)} · 示意位置';
    final Widget view = sample != null
        ? Image.asset('assets/photos/$sample.jpg',
            key: const ValueKey('sample-preview'), fit: BoxFit.cover)
        : (_camera != null
            ? FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                    width: 300,
                    height: 300 * (_camera!.value.aspectRatio),
                    child: CameraPreview(_camera!)))
            : Container(
                color: EcoColors.text.withValues(alpha: 0.85),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(24),
                child: Text(
                    _cameraError == null && ref.read(webcamEnabledProvider)
                        ? '相機準備中…'
                        : '無法開啟相機\n請在 Demo 控制面板選擇範例照片',
                    textAlign: TextAlign.center,
                    style: text.bodyLarge?.copyWith(color: Colors.white)),
              ));
    return Scaffold(
      backgroundColor: EcoColors.background,
      appBar: AppBar(
        backgroundColor: EcoColors.background,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: Text(_titles[widget.kind]!, style: text.titleLarge),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(EcoRadii.card + 4),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    view,
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: CustomPaint(painter: _CornersPainter()),
                    ),
                    Positioned(
                      left: 12,
                      top: 12,
                      child: _Tag(stamp),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 18,
                      child: Center(child: _Tag(_hints[widget.kind]!, big: true)),
                    ),
                    if (_busy)
                      Container(
                        color: Colors.black38,
                        alignment: Alignment.center,
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          const CircularProgressIndicator(color: Colors.white),
                          const SizedBox(height: 12),
                          Text('AI 驗證中…',
                              style: text.titleMedium
                                  ?.copyWith(color: Colors.white)),
                        ]),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Semantics(
              button: true,
              label: '拍照',
              child: GestureDetector(
                key: const ValueKey('shutter'),
                onTap: _busy ? null : _shoot,
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: EcoColors.primary, width: 4),
                  ),
                  padding: const EdgeInsets.all(5),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _busy ? EcoColors.divider : EcoColors.primary),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {this.big = false});

  final String label;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final style = big
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.labelMedium;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: big ? 18 : 10, vertical: big ? 8 : 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: style?.copyWith(color: const Color(0xFF2F3A2A))),
    );
  }
}

/// The four white viewfinder corners from the reference camera screen.
class _CornersPainter extends CustomPainter {
  const _CornersPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const l = 28.0;
    final w = size.width, h = size.height;
    for (final (x, y, dx, dy) in [
      (0.0, 0.0, 1.0, 1.0),
      (w, 0.0, -1.0, 1.0),
      (0.0, h, 1.0, -1.0),
      (w, h, -1.0, -1.0),
    ]) {
      canvas.drawLine(Offset(x, y), Offset(x + dx * l, y), p);
      canvas.drawLine(Offset(x, y), Offset(x, y + dy * l), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
