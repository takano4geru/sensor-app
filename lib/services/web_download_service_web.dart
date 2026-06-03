import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

class WebDownloadService {
  static void downloadCsv(String csvText, String fileName) {
    final bytes = utf8.encode(csvText);
    final blob = web.Blob(
      [Uint8List.fromList(bytes).toJS].toJS,
      web.BlobPropertyBag(type: 'text/csv;charset=utf-8'),
    );
    final url = web.URL.createObjectURL(blob);

    web.HTMLAnchorElement()
      ..href = url
      ..download = fileName
      ..click();

    web.URL.revokeObjectURL(url);
  }
}
