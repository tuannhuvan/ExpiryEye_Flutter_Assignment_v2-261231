import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_tokens.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/widgets/state_view.dart';
import '../../domain/entities/ocr_draft_result.dart';

enum _CameraViewState {
  initializing,
  ready,
  permissionDenied,
  unavailable,
}

/// Màn hình 02: Camera quét nhãn (`ScannerPage`).
/// Tuân thủ `third-party-integration.md`, `security-rbac.md` và `aq-rules.md`:
/// - Xin quyền Camera theo Just-in-Time.
/// - Quản lý vòng đời Camera qua `WidgetsBindingObserver`.
/// - Hỗ trợ bật/tắt Flash, chọn ảnh từ Thư viện, nhập thủ công và xử lý từ chối quyền an toàn.
class ScannerPage extends ConsumerStatefulWidget {
  const ScannerPage({super.key});

  @override
  ConsumerState<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends ConsumerState<ScannerPage>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  _CameraViewState _viewState = _CameraViewState.initializing;
  bool _isFlashOn = false;
  bool _isProcessing = false;
  String? _errorDetail;

  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCameraFlow();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _cameraController;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      if (controller != null && controller.value.isInitialized) {
        _cameraController = null;
        controller.dispose();
      }
    } else if (state == AppLifecycleState.resumed) {
      _initCameraFlow();
    }
  }

  Future<void> _initCameraFlow() async {
    if (!mounted) return;
    setState(() {
      _viewState = _CameraViewState.initializing;
      _errorDetail = null;
    });

    try {
      final permissionStatus = await Permission.camera.request();
      if (!mounted) return;

      if (!permissionStatus.isGranted) {
        setState(() {
          _viewState = _CameraViewState.permissionDenied;
        });
        return;
      }

      final cameras = await availableCameras();
      if (!mounted) return;

      if (cameras.isEmpty) {
        setState(() {
          _viewState = _CameraViewState.unavailable;
          _errorDetail = 'Không tìm thấy camera khả dụng trên thiết bị này.';
        });
        return;
      }

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _cameraController = controller;
        _viewState = _CameraViewState.ready;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _viewState = _CameraViewState.unavailable;
        _errorDetail =
            'Không thể khởi động camera. Bạn có thể chọn ảnh nhãn từ thư viện hoặc nhập thủ công.';
      });
    }
  }

  Future<void> _toggleFlash() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      final nextState = !_isFlashOn;
      await controller.setFlashMode(
        nextState ? FlashMode.torch : FlashMode.off,
      );
      if (!mounted) return;
      setState(() => _isFlashOn = nextState);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thiết bị không hỗ trợ đèn flash.')),
      );
    }
  }

  Future<void> _capturePhoto() async {
    final controller = _cameraController;
    if (controller == null ||
        !controller.value.isInitialized ||
        _isProcessing) {
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final xFile = await controller.takePicture();
      await _processImageAndNavigate(xFile.path);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể chụp ảnh. Vui lòng thử lại hoặc chọn từ thư viện.'),
        ),
      );
    }
  }

  Future<void> _pickFromGallery() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (picked == null) {
        if (!mounted) return;
        setState(() => _isProcessing = false);
        return;
      }
      await _processImageAndNavigate(picked.path);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể mở thư viện ảnh. Vui lòng thử lại.'),
        ),
      );
    }
  }

  Future<void> _processImageAndNavigate(String imagePath) async {
    final ocrService = ref.read(ocrServiceProvider);
    final draft = await ocrService.scanImage(imagePath);
    if (!mounted) return;

    setState(() => _isProcessing = false);
    await Navigator.pushReplacementNamed(
      context,
      AppRoutes.confirm,
      arguments: draft,
    );
  }

  Future<void> _openManualEntry() async {
    const manualDraft = OcrDraftResult(
      photoPath: '',
      confidence: 0.0,
      rawText: '',
    );
    await Navigator.pushReplacementNamed(
      context,
      AppRoutes.confirm,
      arguments: manualDraft,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quét nhãn thực phẩm'),
        actions: [
          if (_viewState == _CameraViewState.ready)
            IconButton(
              tooltip: _isFlashOn ? 'Tắt đèn flash' : 'Bật đèn flash',
              onPressed: _toggleFlash,
              icon: Icon(
                _isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              ),
            ),
          IconButton(
            tooltip: 'Chọn ảnh từ thư viện',
            onPressed: _pickFromGallery,
            icon: const Icon(Icons.photo_library_outlined),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildCameraBody(),
          if (_isProcessing)
            const ColoredBox(
              color: Colors.black54,
              child: LoadingStateView(
                label: 'Đang nhận diện tên và hạn sử dụng...',
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCameraBody() {
    switch (_viewState) {
      case _CameraViewState.initializing:
        return const LoadingStateView(label: 'Đang khởi động camera...');
      case _CameraViewState.permissionDenied:
        return StateView(
          icon: Icons.no_photography_outlined,
          title: 'Cần quyền truy cập Camera',
          message:
              'ExpiryEye cần quyền Camera để quét trực tiếp nhãn và hạn sử dụng thực phẩm. Bạn có thể mở Cài đặt hoặc chọn ảnh có sẵn từ Thư viện.',
          primaryActionLabel: 'Chọn ảnh từ thư viện',
          onPrimaryAction: _pickFromGallery,
          secondaryActionLabel: 'Mở Cài đặt thiết bị',
          onSecondaryAction: () async {
            await openAppSettings();
          },
        );
      case _CameraViewState.unavailable:
        return StateView(
          icon: Icons.videocam_off_outlined,
          title: 'Camera không khả dụng',
          message: _errorDetail ??
              'Không thể kết nối camera trên thiết bị này. Hãy chọn ảnh từ thư viện hoặc nhập nhanh thủ công.',
          primaryActionLabel: 'Chọn ảnh từ thư viện',
          onPrimaryAction: _pickFromGallery,
          secondaryActionLabel: 'Nhập thủ công',
          onSecondaryAction: _openManualEntry,
        );
      case _CameraViewState.ready:
        final controller = _cameraController;
        if (controller == null || !controller.value.isInitialized) {
          return const LoadingStateView(label: 'Đang chuẩn bị khung ngắm...');
        }
        return _CameraReadyView(
          controller: controller,
          isFlashOn: _isFlashOn,
          onCapture: _capturePhoto,
          onPickGallery: _pickFromGallery,
          onManualEntry: _openManualEntry,
        );
    }
  }
}

class _CameraReadyView extends StatelessWidget {
  final CameraController controller;
  final bool isFlashOn;
  final VoidCallback onCapture;
  final VoidCallback onPickGallery;
  final VoidCallback onManualEntry;

  const _CameraReadyView({
    required this.controller,
    required this.isFlashOn,
    required this.onCapture,
    required this.onPickGallery,
    required this.onManualEntry,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              CameraPreview(controller),
              const _ViewfinderOverlay(),
              Positioned(
                top: AppTokens.md,
                left: AppTokens.md,
                right: AppTokens.md,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.md,
                      vertical: AppTokens.xs,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.scrim.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    ),
                    child: Text(
                      'Căn chỉnh tên sản phẩm và ngày HSD vào khung ngắm',
                      textAlign: TextAlign.center,
                      style: textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.lg,
              vertical: AppTokens.md,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  onPressed: onPickGallery,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Thư viện'),
                ),
                SizedBox(
                  width: 72,
                  height: 72,
                  child: FilledButton(
                    onPressed: onCapture,
                    style: FilledButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Icon(Icons.camera_alt_rounded, size: 32),
                  ),
                ),
                TextButton(
                  onPressed: onManualEntry,
                  child: const Text('Nhập tay'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ViewfinderOverlay extends StatelessWidget {
  const _ViewfinderOverlay();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return IgnorePointer(
      child: Center(
        child: Container(
          width: 280,
          height: 190,
          decoration: BoxDecoration(
            border: Border.all(
              color: colorScheme.primaryContainer,
              width: 2.5,
            ),
            borderRadius: BorderRadius.circular(AppTokens.radiusSheet),
          ),
        ),
      ),
    );
  }
}
