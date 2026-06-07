/// Safe JSON parsing extension for `Map<String, dynamic>`.
///
/// Use these methods in every `fromJson` constructor instead of raw
/// `int.parse(json['key'].toString())` calls, which throw a [FormatException]
/// when the API returns null or omits a field entirely.
///
/// Example:
/// ```dart
/// import 'package:owner/app/util/json_parser.dart';
///
/// class MyModel {
///   int? id;
///   double? price;
///
///   MyModel.fromJson(Map<String, dynamic> json) {
///     id    = json.parseInt('id');
///     price = json.parseDouble('price');
///   }
/// }
/// ```
extension JsonParser on Map<String, dynamic> {
  /// Parses [key] as [int]. Returns `null` if the value is absent, null, or
  /// not parseable (e.g. the API sends an empty string).
  int? parseInt(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  /// Parses [key] as [double]. Also promotes plain [int] values.
  double? parseDouble(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString());
  }

  /// Returns [key] as a [String], or `null` if absent or null.
  String? parseString(String key) {
    final value = this[key];
    if (value == null) return null;
    return value.toString();
  }

  /// Parses [key] as [bool].
  /// - Native `bool` values pass through.
  /// - Integers: `0` → `false`, anything else → `true`.
  /// - Strings: `"true"` / `"1"` → `true`, everything else → `false`.
  bool? parseBool(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value != 0;
    final s = value.toString().toLowerCase();
    return s == 'true' || s == '1';
  }
}
