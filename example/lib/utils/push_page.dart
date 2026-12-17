import 'package:material_ui/material_ui.dart';

extension PushPage on BuildContext {
  Future<T?> pushPage<T extends Object?>(Widget page) => Navigator.push(
        this,
        MaterialPageRoute<T>(builder: (_) => page),
      );
}
