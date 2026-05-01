import 'package:lottie/lottie.dart';

void main() async {
  try {
    var composition = await LottieComposition.fromNetwork(
      'https://lottie.host/6b8fbab3-d0e0-452a-9c8b-bb38e17f321b/3Pj0yET71q.lottie',
      decoder: LottieComposition.decodeZip,
    );
    print('Success: ${composition.duration}');
  } catch (e) {
    print('Error: $e');
  }
}
