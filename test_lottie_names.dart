import 'dart:io';
import 'package:archive/archive.dart';

void main() {
  final bytes = File('test.zip').readAsBytesSync();
  final archive = ZipDecoder().decodeBytes(bytes);
  for (final file in archive) {
    print('File: "${file.name}"');
  }
}
