import 'package:material_ui/material_ui.dart';
import 'package:wo_form/src/builder/default_widget/flex_field.dart';
import 'package:wo_form/wo_form.dart';

class NumField extends StatefulWidget {
  const NumField(this.data, {super.key});

  final WoFieldData<NumInput, num?> data;

  @override
  State<NumField> createState() => _NumFieldState();
}

class _NumFieldState extends State<NumField> {
  TextEditingController? controller;

  @override
  void initState() {
    super.initState();
    if (widget.data.input.uiSettings?.style == null ||
        widget.data.input.uiSettings?.style == NumInputStyle.selector) {
      controller = TextEditingController(
        text: widget.data.value?.toString() ?? '',
      );
    }
  }

  @override
  void dispose() {
    super.dispose();
    controller?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final min = widget.data.input.minBound;
    final max = widget.data.input.maxBound;

    return FlexField(
      headerFlex: widget.data.input.uiSettings?.headerFlex ?? 10,
      labelText: widget.data.input.uiSettings?.labelText,
      labelMaxLines: widget.data.input.uiSettings?.labelMaxLines,
      helperText: widget.data.input.uiSettings?.helperText,
      helperMaxLines: widget.data.input.uiSettings?.helperMaxLines,
      errorText: widget.data.errorText,
      disableMode: widget.data.onValueChanged == null
          ? FlexFieldDisableMode.header
          : FlexFieldDisableMode.none,
      child: widget.data.input.uiSettings?.style == NumInputStyle.slider
          ? Slider(
              padding: EdgeInsets.zero,
              value:
                  (widget.data.value ?? widget.data.input.initialValue ?? min)
                      .toDouble(),
              min: min.toDouble(),
              max: (max ?? min + 1).toDouble(),
              onChanged: widget.data.onValueChanged,
            )
          : NumSelector(
              controller: controller,
              onChanged: widget.data.onValueChanged,
              axis: Axis.horizontal,
              minCount: min,
              maxCount: max,
              unit: widget.data.input.uiSettings?.unit,
            ),
    );
  }
}
