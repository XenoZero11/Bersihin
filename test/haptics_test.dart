import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bersihin/core/utils/haptics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      calls.add(call);
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  test('tap mengirim getaran selectionClick', () async {
    await Haptics.tap();
    expect(calls.single.method, 'HapticFeedback.vibrate');
    expect(calls.single.arguments, 'HapticFeedbackType.selectionClick');
  });

  test('light mengirim getaran lightImpact', () async {
    await Haptics.light();
    expect(calls.single.arguments, 'HapticFeedbackType.lightImpact');
  });

  test('medium mengirim getaran mediumImpact', () async {
    await Haptics.medium();
    expect(calls.single.arguments, 'HapticFeedbackType.mediumImpact');
  });
}
