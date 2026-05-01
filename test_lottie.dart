import 'dart:io';
import 'package:lottie/lottie.dart';

void main() async {
  final bytes = File('test.zip').readAsBytesSync();
  try {
    var comp = await LottieComposition.decodeZip(bytes, filePicker: (files) {
      print('Files: ${files.map((f) => f.name).toList()}');
      return files.firstWhere((f) => f.name.endsWith('.json') && !f.name.contains('manifest'));
    });
    print('Success: ${comp}');
  } catch (e) {
    print('Error: $e');
  }
}
