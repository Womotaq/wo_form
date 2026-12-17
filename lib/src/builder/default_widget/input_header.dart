import 'package:material_ui/material_ui.dart';
import 'package:wo_form/wo_form.dart';

/// By default, used by [StringField] and [SelectField].
class InputHeader extends StatelessWidget {
  const InputHeader(this.data, {super.key});

  final WoFormInputHeaderData data;

  @override
  Widget build(BuildContext context) {
    final labelText = data.labelText ?? '';
    final helperText = data.helperText ?? '';
    final errorText = data.errorText ?? '';

    // If there's truly nothing to show beyond the main child or
    // its layout hints, shrink.
    if (labelText.isEmpty &&
        errorText.isEmpty &&
        helperText.isEmpty &&
        data.trailing == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final inputDecorationTheme = theme.inputDecorationTheme;

    final subtitleWidget = errorText.isNotEmpty
        ? Text(
            errorText,
            style:
                inputDecorationTheme.errorStyle ??
                theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
          )
        : helperText.isNotEmpty
        ? Text(
            helperText,
            style:
                inputDecorationTheme.helperStyle ?? theme.textTheme.labelMedium,
            maxLines: data.helperMaxLines,
            overflow: TextOverflow.ellipsis,
          )
        : null;

    return InkWell(
      onTap: data.onTap,
      child: Padding(
        padding:
            data.padding ??
            EdgeInsets.symmetric(
              horizontal: 16,
              vertical: data.shrinkWrap ? 0 : 4,
            ),
        child: Row(
          children: [
            if (data.prefixIcon != null) ...[
              ?data.prefixIcon,
              const SizedBox(width: 16),
            ],
            Expanded(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: data.shrinkWrap ? 0 : 56,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (labelText.isNotEmpty)
                      Text(
                        labelText,
                        style:
                            theme.inputDecorationTheme.labelStyle ??
                            theme.textTheme.bodyLarge,
                        maxLines: data.labelMaxLines,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ?subtitleWidget,
                  ],
                ),
              ),
            ),
            if (data.trailing != null)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: data.trailing,
              ),
          ],
        ),
      ),
    );
  }
}
