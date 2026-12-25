import 'dart:convert';
import 'package:web/web.dart' as web;

Future<String> saveAndOpenPdf(List<int> bytes, String filename) async {
  final b64 = base64Encode(bytes);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = 'data:application/pdf;base64,$b64'
    ..download = filename;
  anchor.click();
  return 'Downloaded $filename via browser';
}
