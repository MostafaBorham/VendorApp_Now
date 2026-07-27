import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/auth_text_field.dart';

Color? enabledBorderColor(WidgetTester tester) {
  final decoration = tester
      .widget<TextField>(find.byType(TextField))
      .decoration!;
  return (decoration.enabledBorder as OutlineInputBorder).borderSide.color;
}

void main() {
  testWidgets('AuthTextField darkens its border once focused or filled', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthTextField(
            label: 'Email',
            controller: controller,
            hintText: 'Enter your email',
            prefixIcon: const Icon(Icons.mail),
          ),
        ),
      ),
    );

    expect(enabledBorderColor(tester), AppColors.neutral400);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(enabledBorderColor(tester), AppColors.neutral1000);

    // Still "in use" after the field loses focus, because it now has a value.
    await tester.enterText(find.byType(TextField), 'vendor@example.com');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(enabledBorderColor(tester), AppColors.neutral1000);

    controller.clear();
    await tester.pump();
    expect(enabledBorderColor(tester), AppColors.neutral400);
  });
}
