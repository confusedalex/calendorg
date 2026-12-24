import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';

const tagPalette = <Color>[
  Color(0xFF5B7DB1),
  Color(0xFF6E9F7A),
  Color(0xFFC8664A),
  Color(0xFFD4A13A),
  Color(0xFF8E6AA8),
  Color(0xFF3E8E8C),
  Color(0xFFC9708A),
  Color(0xFF8A8F4A),
  Color(0xFF7A7F87),
];

final untaggedColor = tagPalette.last;

Color nextTagColor(Iterable<TagColor> used) {
  final taken = used.map((t) => t.color.value32bit).toSet();
  return tagPalette.firstWhere(
    (color) => !taken.contains(color.value32bit),
    orElse: () => tagPalette.first,
  );
}

@immutable
class TagColor {
  final String tag;
  final Color color;

  const TagColor(this.tag, this.color);

  TagColor.fromJson(Map<String, dynamic> json)
    : tag = json['tag'] as String,
      color = Color(json['color'] as int);

  Map<String, dynamic> toJson() {
    return {'tag': tag, 'color': color.value32bit};
  }

  @override
  int get hashCode => Object.hash(tag, color.value32bit);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TagColor) return false;
    return tag == other.tag && color.value32bit == other.color.value32bit;
  }

  @override
  String toString() {
    return 'TagColor(tag: $tag, color: $color)';
  }
}
