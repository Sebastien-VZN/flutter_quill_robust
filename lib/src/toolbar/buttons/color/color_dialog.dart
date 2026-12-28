// flutter_colorpicker is still built on the Material library of the Flutter SDK.
// ignore: deprecated_member_use, migrate_design_widgets
import 'package:flutter/material.dart' as legacy show Material, MaterialType;
import 'package:flutter_colorpicker/flutter_colorpicker.dart' as color_picker show ColorPicker, MaterialPicker, colorToHex;

import 'package:flutter_quill/src/document/style.dart';
import 'package:flutter_quill/src/editor_toolbar_shared/color.dart';
import 'package:flutter_quill/src/l10n/extensions/localizations_ext.dart';
import 'package:material_ui/material_ui.dart';

enum PickerType { material, color }

class ColorPickerDialog extends StatefulWidget {
  const ColorPickerDialog({
    required this.isBackground,
    required this.onRequestChangeColor,
    required this.isToggledColor,
    required this.selectionStyle,
    super.key,
  });
  final bool isBackground;

  final bool isToggledColor;
  final void Function(BuildContext context, Color? color) onRequestChangeColor;
  final Style selectionStyle;

  @override
  State<ColorPickerDialog> createState() => ColorPickerDialogState();
}

class ColorPickerDialogState extends State<ColorPickerDialog> {
  PickerType pickerType = PickerType.material;
  Color selectedColor = Colors.black;

  late final TextEditingController hexController;
  late void Function(void Function()) colorBoxSetState;

  @override
  void initState() {
    super.initState();
    if (widget.isToggledColor) {
      selectedColor = widget.isBackground
          ? hexToColor(widget.selectionStyle.attributes['background']?.stringValue)
          : hexToColor(widget.selectionStyle.attributes['color']?.stringValue);
    }
    hexController = TextEditingController(text: color_picker.colorToHex(selectedColor));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.loc.selectColor),
      actions: [
        TextButton(
          onPressed: () {
            widget.onRequestChangeColor(context, selectedColor);
            Navigator.of(context).pop();
          },
          child: Text(context.loc.ok),
        ),
      ],
      backgroundColor: Theme.of(context).canvasColor,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      pickerType = PickerType.material;
                    });
                  },
                  child: Text(context.loc.material),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      pickerType = PickerType.color;
                    });
                  },
                  child: Text(context.loc.color),
                ),
                TextButton(
                  onPressed: () {
                    widget.onRequestChangeColor(context, null);
                    Navigator.of(context).pop();
                  },
                  child: Text(context.loc.clear),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Column(
              children: [
                if (pickerType == PickerType.material)
                  _LegacyMaterialScope(
                    child: color_picker.MaterialPicker(
                      pickerColor: selectedColor,
                      onColorChanged: (color) {
                        widget.onRequestChangeColor(context, color);
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                if (pickerType == PickerType.color)
                  _LegacyMaterialScope(
                    child: color_picker.ColorPicker(
                      pickerColor: selectedColor,
                      onColorChanged: (color) {
                        widget.onRequestChangeColor(context, color);
                        hexController.text = colorToHex(color);
                        selectedColor = color;
                        colorBoxSetState(() {});
                      },
                    ),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    SizedBox(
                      width: 100,
                      height: 60,
                      child: TextFormField(
                        controller: hexController,
                        onChanged: (value) {
                          selectedColor = hexToColor(value);
                          colorBoxSetState(() {});
                        },
                        decoration: InputDecoration(labelText: context.loc.hex, border: const OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 10),
                    StatefulBuilder(
                      builder: (context, mcolorBoxSetState) {
                        colorBoxSetState = mcolorBoxSetState;
                        return Container(
                          width: 25,
                          height: 25,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black45),
                            color: selectedColor,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Gives the pickers of `flutter_colorpicker` the theme, translations and
/// Material ancestor of the SDK Material library they still rely on.
///
/// To be removed once `flutter_colorpicker` has moved to `material_ui`.
class _LegacyMaterialScope extends StatelessWidget {
  const _LegacyMaterialScope({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Official bridge, deprecated from the start because it is temporary.
    // ignore: deprecated_member_use
    return MaterialUiCompatibilityBridge(
      child: legacy.Material(type: legacy.MaterialType.transparency, child: child),
    );
  }
}
