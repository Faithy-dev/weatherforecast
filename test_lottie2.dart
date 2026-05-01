import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';

Widget buildLottie() {
  return Lottie.network(
    'https://lottie.host/6b8fbab3-d0e0-452a-9c8b-bb38e17f321b/3Pj0yET71q.lottie',
    decoder: LottieComposition.decodeZip,
  );
}
