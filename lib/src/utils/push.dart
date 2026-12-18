// ignore_for_file: unused_field

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:popover/popover.dart';
import 'package:wo_form/src/utils/extensions.dart';
import 'package:wo_form/wo_form.dart';

/// All the methods in this class follow the PushContextDef signature.
class Push {
  static Future<T?> page<T extends Object?>({
    required BuildContext context,
    required Widget child,
    LayoutMethod layout = LayoutMethod.scrollable,
    bool dismissible = false,
  }) => context.pushPage(child, dismissible: dismissible);

  /// Use this method when you want to push a widget in a new page,
  /// but this widget isn't a page, i.e. it doesn't have navigation controls.
  static Future<T?> screen<T extends Object?>({
    required BuildContext context,
    required Widget child,
    LayoutMethod layout = LayoutMethod.scrollable,
    bool dismissible = false,
  }) => page(
    context: context,
    child: Scaffold(appBar: AppBar(), body: child),
    layout: layout,
    dismissible: dismissible,
  );

  static Future<V?> dialog<V extends Object?>({
    required Widget child,
    required BuildContext context,
    bool dismissible = true,
    LayoutMethod layout = LayoutMethod.scrollable,
  }) => showDialog(
    context: context,
    barrierDismissible: dismissible,
    builder: (context) => Dialog(clipBehavior: Clip.hardEdge, child: child),
  );

  static Future<T?> modalBottomSheet<T extends Object?>({
    required BuildContext context,
    required Widget child,

    /// If scrollable, the child is wrapped inside a DraggableScrollableSheet.
    /// The modal starts at .7% of the screen height.
    ///
    /// If shrinkWrap, the modal does the same size as its child.
    ///
    /// If flexible, the modal does the same size as initialBottomSheetSize.
    LayoutMethod layout = LayoutMethod.scrollable,
    bool dismissible = true,
    double initialBottomSheetSize = .7,
    Color? backgroundColor,
  }) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: dismissible,
    // When isDismissible is set to true, if the drag is enabled, the modal
    // still can be closed by swapping down, so we need to disable it.
    enableDrag: dismissible,
    clipBehavior: Clip.hardEdge,
    backgroundColor: backgroundColor,
    builder: (context) => switch (layout) {
      LayoutMethod.scrollable => DraggableScrollableControllerProvider(
        builder: (context, draggableController) => DraggableScrollableSheet(
          controller: draggableController,
          expand: false,
          initialChildSize: initialBottomSheetSize,
          minChildSize: initialBottomSheetSize * 2 / 3,
          shouldCloseOnMinExtent: dismissible,
          builder: (context, scrollController) => ScrollControllerProvider(
            controller: scrollController,
            child: child,
          ),
        ),
      ),
      LayoutMethod.flexible => SizedBox(
        height:
            // Move all the modal up when the keyboard appears
            MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).size.height * initialBottomSheetSize,
        child: child,
      ),
      LayoutMethod.shrinkWrap => Padding(
        padding: EdgeInsets.only(
          // When WoForm uses LayoutMethod.shrinkWrap, it isn't wrapped
          // by a Scaffold, so it doesn't deal with the keyboard.
          // See : https://stackoverflow.com/questions/53869078/how-to-move-bottomsheet-along-with-keyboard-which-has-textfieldautofocused-is-t
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: child,
      ),
    },
  );

  static Future<T?> menu<T extends Object?>({
    required BuildContext context,
    required Widget child,
    LayoutMethod layout = LayoutMethod.scrollable,
    bool dismissible = true,
    double overlayMaxWidth = 256,
    double overlayMaxHeight = 384,
  }) => showPopover(
    context: context,
    barrierDismissible: dismissible,
    style: PopoverStyle(
      backgroundColor: Theme.of(context).colorScheme.surfaceBright,
    ),
    constraints: BoxConstraints(
      maxWidth: overlayMaxWidth,
      minWidth: layout.shrinks ? 0 : overlayMaxWidth,
      maxHeight: overlayMaxHeight,
      minHeight: layout.shrinks ? 0 : overlayMaxHeight,
    ),
    // Since its version 0.5.0, popover doesn't wrap its body in a Material,
    // which ListTile and InkWell need.
    bodyBuilder: (_) => Material(type: MaterialType.transparency, child: child),
  );

  // The folowing fields are simply here to ensure
  // the methods follow PushDef's signature
  static const PushDef _page = page;
  static const PushDef _screen = screen;
  static const PushDef _dialog = dialog;
  static const PushDef _modalBottomSheet = modalBottomSheet;
  static const PushDef _menu = menu;
}

typedef PushDef =
    Future<T?> Function<T extends Object?>({
      required BuildContext context,
      required Widget child,
      LayoutMethod layout,
      bool dismissible,
    });

class PushDefNullableConverter extends JsonConverter<PushDef?, String?> {
  const PushDefNullableConverter();

  @override
  PushDef? fromJson(String? json) => switch (json) {
    null => null,
    'page' => Push.page,
    'screen' => Push.screen,
    'dialog' => Push.dialog,
    'modalBottomSheet' => Push.modalBottomSheet,
    'menu' => Push.menu,
    _ => null,
  };

  @override
  String? toJson(PushDef? object) => switch (object) {
    null => null,
    Push.page => 'page',
    Push.screen => 'screen',
    Push.dialog => 'dialog',
    Push.modalBottomSheet => 'modalBottomSheet',
    Push.menu => 'menu',
    _ => null,
  };
}

class DraggableScrollableControllerProvider extends StatefulWidget {
  const DraggableScrollableControllerProvider({
    required this.builder,
    super.key,
  });

  final Widget Function(
    BuildContext context,
    DraggableScrollableController controller,
  )
  builder;

  @override
  State<DraggableScrollableControllerProvider> createState() =>
      _DraggableScrollableControllerProviderState();
}

class _DraggableScrollableControllerProviderState
    extends State<DraggableScrollableControllerProvider>
    with WidgetsBindingObserver {
  final DraggableScrollableController _controller =
      DraggableScrollableController();

  double _keyboardSize = 0;
  double _totalDelta = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  /// This is called automatically whenever the keyboard slides up or down.
  @override
  void didChangeMetrics() {
    _handleKeyboardMetrics();
  }

  void _handleKeyboardMetrics() {
    final view = View.of(context);
    final bottomInset = view.viewInsets.bottom;
    final screenHeight = view.physicalSize.height / view.devicePixelRatio;

    final currentKeyboardSize = bottomInset / screenHeight;

    if (currentKeyboardSize != _keyboardSize) {
      if (_controller.isAttached) {
        final delta = currentKeyboardSize - _keyboardSize;

        final newControllerSizeRaw = clampDouble(
          _controller.size + delta,
          0,
          1,
        );

        final double newTotalDelta = max(
          0,
          _totalDelta + newControllerSizeRaw - _controller.size,
        );

        final effectiveDelta = newTotalDelta - _totalDelta;
        final newControllerSize = _controller.size + effectiveDelta;

        _totalDelta = newTotalDelta;
        _keyboardSize = currentKeyboardSize;

        // Use SchedulerBinding to ensure the jump happens after the
        // current engine pass, avoiding layout conflicts.
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (_controller.isAttached) {
            _controller.jumpTo(newControllerSize);
          }
        });
      } else {
        // Even if not attached, keep track of the keyboard state
        _keyboardSize = currentKeyboardSize;
      }
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}
