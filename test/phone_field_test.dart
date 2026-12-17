import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:wo_form/wo_form.dart';

void main() {
  testWidgets('the value has no national prefix after the country code', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: PhoneFieldLocalization.delegates,
        home: Scaffold(
          body: WoFormTheme(
            data: const WoFormThemeData(defaultPhoneCoutry: IsoCode.FR),
            child: WoForm(
              children: [
                StringInput(
                  id: 'phone',
                  uiSettings: StringInputUiSettings.phone(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.enterText(find.byType(EditableText), '0612345678');
    await tester.pump();

    final cubit = tester
        .element(find.byType(EditableText))
        .read<WoFormValuesCubit>();
    expect(cubit.state.get<String>('#phone'), '+33 6 12 34 56 78');
  });
}
