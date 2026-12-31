import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Dịch vụ lưu trữ ảnh an toàn trong sandbox của ứng dụng.
/// Tuân thủ `docs/core-rules/be-rules.md` và `docs/core-rules/security-rbac.md`:
/// - Copy ảnh từ thư mục cache tạm sang `getApplicationDocumentsDirectory()/food_images/`.
/// - Sanitize tên file bằng UUID và chỉ chấp nhận phần mở rộng ảnh hợp lệ.
/// - Xóa tệp ảnh vật lý khi xóa thực phẩm.
class ImageStorageService {
  static const String _subDirName = 'food_images';
  static const Set<String> _allowedExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.heic',
  };

  final Uuid _uuid;

  const ImageStorageService({this._uuid = const Uuid()});

  Future<Directory> _getSandboxImagesDir() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(appDocDir.path, _subDirName));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    return imagesDir;
  }

  /// Copy ảnh tạm sang thư mục sandbox vĩnh viễn và trả về đường dẫn mới.
  /// Nếu ảnh đã nằm trong sandbox thì giữ nguyên.
  Future<String?> persistImage(String? sourcePath) async {
    if (sourcePath == null || sourcePath.trim().isEmpty) return null;
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) return null;

    final sandboxDir = await _getSandboxImagesDir();
    final canonicalSource = p.normalize(sourceFile.absolute.path);
    final canonicalSandbox = p.normalize(sandboxDir.absolute.path);

    if (p.isWithin(canonicalSandbox, canonicalSource)) {
      return canonicalSource;
    }

    final rawExt = p.extension(sourcePath).toLowerCase();
    final safeExt = _allowedExtensions.contains(rawExt) ? rawExt : '.jpg';
    final safeFileName = '${_uuid.v4()}$safeExt';
    final destinationPath = p.join(canonicalSandbox, safeFileName);

    await sourceFile.copy(destinationPath);
    return destinationPath;
  }

  /// Chỉ cho phép xóa tệp nằm bên trong sandbox `food_images/` để bảo vệ dữ liệu hệ thống.
  Future<void> deleteImageIfInSandbox(String? photoPath) async {
    if (photoPath == null || photoPath.trim().isEmpty) return;
    try {
      final sandboxDir = await _getSandboxImagesDir();
      final canonicalTarget = p.normalize(File(photoPath).absolute.path);
      final canonicalSandbox = p.normalize(sandboxDir.absolute.path);

      if (!p.isWithin(canonicalSandbox, canonicalTarget)) {
        return;
      }

      final file = File(canonicalTarget);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Không làm gián đoạn luồng xóa DB nếu tệp vật lý đã bị gỡ trước đó.
    }
  }
}
