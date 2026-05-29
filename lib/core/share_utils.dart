import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class ShareUtils {
  static Future<String?> prepareImageFile(String imageUrl) async {
    try {
      if (kIsWeb) return null; // path_provider is not supported on web for file system access
      final directory = await getTemporaryDirectory();
      final fileName = p.basename(imageUrl.split('?').first);
      final filePath = p.join(directory.path, fileName);
      final file = File(filePath);

      if (await file.exists()) {
        return filePath;
      }

      if (imageUrl.startsWith('assets/')) {
        final byteData = await rootBundle.load(imageUrl);
        await file.writeAsBytes(byteData.buffer.asUint8List());
        return filePath;
      } else if (imageUrl.startsWith('http')) {
        final response = await http.get(Uri.parse(imageUrl));
        if (response.statusCode == 200) {
          await file.writeAsBytes(response.bodyBytes);
          return filePath;
        }
      }
    } catch (e) {
      debugPrint('Error preparing image for share: $e');
    }
    return null;
  }
}
