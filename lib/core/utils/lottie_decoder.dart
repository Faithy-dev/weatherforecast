import 'package:lottie/lottie.dart';

Future<LottieComposition?> customDotLottieDecoder(List<int> bytes) {
  return LottieComposition.decodeZip(
    bytes,
    filePicker: (files) {
      for (final f in files) {
        if (f.name.endsWith('.json') && !f.name.contains('manifest.json')) {
          return f;
        }
      }
      return files.first;
    },
  );
}
