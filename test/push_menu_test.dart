import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wo_form/wo_form.dart';

void main() {
  testWidgets('a select input opens its choices in a menu', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WoForm(
            children: const [
              SelectInput<String>(
                id: 'city',
                maxCount: 1,
                availibleValues: ['Paris', 'Tokyo'],
                initialValues: ['Paris'],
                uiSettings: SelectInputUiSettings(
                  childrenVisibility: ChildrenVisibility.whenAsked,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Paris'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Tokyo'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // The menu is closed, and the field shows the new choice.
    expect(find.text('Paris'), findsNothing);
    expect(find.text('Tokyo'), findsOneWidget);
  });
}
