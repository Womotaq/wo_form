import 'package:material_ui/material_ui.dart';
import 'package:wo_form/wo_form.dart';

enum FlexFieldDisableMode { none, header, all }

class FlexField extends StatelessWidget {
  const FlexField({
    required this.child,
    this.nodeFlex,
    required this.headerFlex,
    this.labelText,
    this.labelMaxLines,
    this.helperText,
    this.helperMaxLines,
    this.errorText,
    this.trailing,
    this.prefixIcon,
    this.onTapHeader,
    this.shrinkWrapHeader = true,
    this.disableMode = FlexFieldDisableMode.none,
    this.padding,
    this.headerBuilder,
    super.key,
  });

  final Widget child;

  final int? nodeFlex;

  /// If null or O, header will be placed above the field.
  /// Else, header and selector will be in a the same row.
  /// If -1, the field will take as much space as he wants
  /// (might not work with all fields).
  /// Else, the field will be wrapped in a Flexible with a flex value of 10,
  /// and the header with a flex value of [headerFlex].
  final int? headerFlex;

  // --- HEADER ---
  final String? labelText;
  final int? labelMaxLines;
  final String? helperText;
  final int? helperMaxLines;
  final String? errorText;
  final Widget? trailing;
  final VoidCallback? onTapHeader;
  final bool shrinkWrapHeader;

  /// By default :
  /// - horizontal : 16
  /// - vertical : 8 (+ 4 on top if not [shrinkWrapHeader])
  final EdgeInsets? padding;
  final InputHeaderBuilderDef? headerBuilder;

  final Widget? prefixIcon;
  final FlexFieldDisableMode disableMode;

  @override
  Widget build(BuildContext context) {
    final padding =
        this.padding ??
        const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        );

    final header =
        (headerBuilder ??
                WoFormTheme.of(context)?.inputHeaderBuilder ??
                InputHeader.new)
            .call(
              WoFormInputHeaderData(
                labelText: labelText,
                labelMaxLines: labelMaxLines,
                helperText: helperText,
                helperMaxLines: helperMaxLines,
                errorText: errorText,
                trailing: trailing,
                onTap: onTapHeader,
                shrinkWrap: shrinkWrapHeader,
                padding: EdgeInsets.only(
                  left: padding.left,
                  right: padding.right,
                  top: shrinkWrapHeader ? 0 : 4,
                  bottom: shrinkWrapHeader ? 0 : 4,
                ),
              ),
            );

    final headerDisabled = disableMode == FlexFieldDisableMode.header
        ? Opacity(opacity: 0.3, child: header)
        : header;

    return Opacity(
      opacity: disableMode == FlexFieldDisableMode.all ? 0.3 : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: padding.top),
          if (headerFlex == null || headerFlex == 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: headerDisabled,
            ),
          Flexible(
            flex: nodeFlex == null ? 0 : 1,
            child: Flex(
              direction: Axis.horizontal,
              // This sticks the prefixIcon to the top
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (prefixIcon != null)
                  Padding(
                    padding: EdgeInsets.only(left: padding.left),
                    child: prefixIcon,
                  ),
                Expanded(
                  child: Row(
                    // This keeps the header & the child centered
                    children: [
                      if (headerFlex != null && headerFlex != 0)
                        Expanded(
                          flex: headerFlex == -1 ? 1 : headerFlex!,
                          child: headerDisabled,
                        )
                      else
                        SizedBox(width: padding.left),
                      Expanded(
                        flex: headerFlex == -1 ? 0 : 10,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: child,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: padding.right),
              ],
            ),
          ),
          SizedBox(height: padding.bottom),
        ],
      ),
    );
  }
}
