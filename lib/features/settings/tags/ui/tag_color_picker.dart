import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/tag_colors/tag_color.dart';
import '../../../../util.dart';

class TagColorPicker extends StatelessWidget {
  final Color color;
  final ValueChanged<Color> onChanged;

  const TagColorPicker({
    super.key,
    required this.color,
    required this.onChanged,
  });

  static final _swatches = {
    for (final color in tagPalette) ColorTools.createPrimarySwatch(color): '',
  };

  @override
  Widget build(BuildContext context) => ColorPicker(
    color: color,
    padding: EdgeInsets.zero,
    onColorChanged: onChanged,
    width: 36,
    height: 36,
    spacing: 8,
    runSpacing: 8,
    borderRadius: 18,
    enableShadesSelection: false,
    customColorSwatchesAndNames: _swatches,
    pickersEnabled: const {
      ColorPickerType.primary: false,
      ColorPickerType.accent: false,
      ColorPickerType.custom: true,
      ColorPickerType.wheel: true,
    },
    pickerTypeLabels: {
      ColorPickerType.custom: context.l10n.tag_palette,
      ColorPickerType.wheel: context.l10n.tag_custom_color,
    },
  );
}
