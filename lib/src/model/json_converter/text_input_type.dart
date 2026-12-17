import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

class TextInputTypeConverter extends JsonConverter<TextInputType?, String?> {
  const TextInputTypeConverter();

  @override
  String? toJson(TextInputType? object) =>
      object == null ? null : (object.toJson()['name'] as String).substring(14);

  @override
  TextInputType? fromJson(String? json) =>
      json == null ? null : TextInputTypeX.fromName(json);
}

extension TextInputTypeX on TextInputType {
  static TextInputType? fromName(String typeName) =>
      TextInputType.values.firstWhereOrNull((type) => type.name == typeName);

  String get name => (toJson()['name'] as String).substring(14);
}
