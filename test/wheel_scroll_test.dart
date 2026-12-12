import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/navigation/wheel_scroll_controller.dart';

void main() {
  late WheelScrollController controller;

  Future<TestPointer> pumpList(WidgetTester tester) async {
    controller = WheelScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(
      home: ListView(
        controller: controller,
        children: [for (var i = 0; i < 100; i++) const SizedBox(height: 100)],
      ),
    ));
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(pointer.hover(const Offset(200, 300)));
    return pointer;
  }

  testWidgets('a wheel notch glides to its target', (tester) async {
    final pointer = await pumpList(tester);

    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 100)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(controller.offset, inExclusiveRange(0, 100));

    await tester.pumpAndSettle();
    expect(controller.offset, 100);
  });

  testWidgets('quick notches add up', (tester) async {
    final pointer = await pumpList(tester);

    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 100)));
    await tester.pump(const Duration(milliseconds: 30));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 100)));
    await tester.pumpAndSettle();
    expect(controller.offset, 200);
  });

  testWidgets('small trackpad steps move the page at once', (tester) async {
    final pointer = await pumpList(tester);

    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 12)));
    await tester.pump();
    expect(controller.offset, 12);
  });
}
