import 'package:flutter_quill/src/editor/raw_editor/builders/leading_block_builder.dart';
import 'package:flutter_quill/src/editor/style_widgets/style_widgets.dart';
import 'package:material_ui/material_ui.dart';

Widget checkboxLeading(LeadingConfig config) =>
    QuillCheckboxPoint(size: config.lineSize!, value: config.value, enabled: config.enabled!, onChanged: config.onCheckboxTap);
