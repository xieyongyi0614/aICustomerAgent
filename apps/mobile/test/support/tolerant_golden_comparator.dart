import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class TolerantGoldenComparator extends LocalFileComparator {
  TolerantGoldenComparator(Uri basedir, {this.tolerance = rasterNoiseBudget})
      : assert(tolerance >= 0 && tolerance <= 1),
        super(basedir.resolve('goldens.dart'));

  /// 基线在开发机（Windows）生成、CI 在 Linux 比对，字形与圆角抗锯齿会产生约
  /// 0.22%~0.27% 的恒定噪声；预算留到 1%，仍远小于任何真实视觉改动的面积。
  static const double rasterNoiseBudget = 0.01;

  final double tolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    final passed = result.passed || result.diffPercent <= tolerance;
    if (passed) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
