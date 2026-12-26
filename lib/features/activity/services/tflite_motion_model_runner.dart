import 'package:flutter_litert/flutter_litert.dart';

/// TFLite adapter for the motion classifier contract.
///
/// Loading is explicit so devices without a bundled model can keep using the
/// deterministic on-device fallback.
class TfliteMotionModelRunner {
  TfliteMotionModelRunner._(this._interpreter);

  final Interpreter _interpreter;

  static Future<TfliteMotionModelRunner> load({
    String assetPath = 'assets/models/motion_activity.tflite',
  }) async {
    return TfliteMotionModelRunner._(await Interpreter.fromAsset(assetPath));
  }

  List<double> run(List<double> features) {
    final input = [features];
    final output = [List<double>.filled(5, 0)];
    _interpreter.run(input, output);
    return output.first;
  }

  void close() => _interpreter.close();
}
