import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_html/html.dart' as html;
import 'package:finance_27/core/localization_provider.dart';

/// Exports PNG bytes uniformly across Web, Android, iOS, macOS, and Windows.
Future<void> exportPngBytes({
  required BuildContext context,
  required WidgetRef ref,
  required Uint8List bytes,
  required String fileName,
}) async {
  if (kIsWeb) {
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..setAttribute('download', fileName)
      ..click();
    html.Url.revokeObjectUrl(url);

    if (context.mounted) {
      final msg = AppStrings.get(ref, 'export_success_png')
          .replaceAll('{path}', fileName);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          duration: const Duration(seconds: 5),
          backgroundColor: Colors.green,
        ),
      );
    }
    return;
  }

  final isGalleryPlatform = defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  if (isGalleryPlatform) {
    final tempDir = await getTemporaryDirectory();
    final filePath = '${tempDir.path}/$fileName';
    final file = File(filePath);
    await file.writeAsBytes(bytes);
    try {
      await Gal.putImage(filePath);
    } finally {
      try {
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }

    if (context.mounted) {
      final msg = AppStrings.get(ref, 'export_success_png')
          .replaceAll('{path}', fileName);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          duration: const Duration(seconds: 5),
          backgroundColor: Colors.green,
        ),
      );
    }
    return;
  }

  final dir = (await getDownloadsDirectory()) ??
      (await getApplicationDocumentsDirectory());
  final filePath = '${dir.path}${Platform.pathSeparator}$fileName';
  final file = File(filePath);
  await file.writeAsBytes(bytes);

  if (context.mounted) {
    final msg = AppStrings.get(ref, 'export_success_png')
        .replaceAll('{path}', filePath);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 5),
        backgroundColor: Colors.green,
      ),
    );
  }
}
