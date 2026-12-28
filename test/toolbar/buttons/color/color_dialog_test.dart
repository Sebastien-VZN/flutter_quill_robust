import 'package:flutter_colorpicker/flutter_colorpicker.dart' show ColorPicker, ColorPickerArea, MaterialPicker;
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/src/editor_toolbar_shared/color.dart';
import 'package:flutter_quill/src/l10n/extensions/localizations_ext.dart';
import 'package:flutter_quill/src/toolbar/buttons/color/color_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/utils/quill_test_app.dart';

void main() {
  group('$ColorPickerDialog', () {
    testWidgets('hexController is initialized correctly after selectedColor when isToggledColor is true', (tester) async {
      for (final isBackground in {true, false}) {
        const exampleColor = Colors.red;
        final colorHex = colorToHex(exampleColor);

        final selectionStyle = const Style().put(
          FormatAttribute(
            key: isBackground ? FormatAttribute.background.key : FormatAttribute.color.key,
            scope: FormatScope.inline,
            value: colorHex,
            valueType: FormatValueType.nullableString,
          ),
        );
        final widget = ColorPickerDialog(
          isBackground: isBackground,
          onRequestChangeColor: (context, color) {},
          isToggledColor: true,
          selectionStyle: selectionStyle,
        );

        await tester.pumpWidget(QuillTestApp.withScaffold(widget));

        expect(find.widgetWithText(TextFormField, colorHex), findsOneWidget);

        final state = tester.state(find.byType(ColorPickerDialog)) as ColorPickerDialogState;

        final selectedColor = hexToColor(state.hexController.text);

        expect(state.selectedColor, equals(selectedColor));
        expect(state.hexController.text, equals(colorToHex(selectedColor)));
      }
    });

    testWidgets('both pickers build and respond under a material_ui app', (tester) async {
      Color? requested;
      await tester.pumpWidget(
        QuillTestApp.withScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => ColorPickerDialog(
                  isBackground: false,
                  onRequestChangeColor: (context, color) => requested = color,
                  isToggledColor: false,
                  selectionStyle: const Style(),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(MaterialPicker), findsOneWidget);
      expect(tester.takeException(), isNull);

      final dialog = tester.element(find.byType(ColorPickerDialog));
      await tester.tap(find.text(dialog.loc.color));
      await tester.pumpAndSettle();
      expect(find.byType(ColorPicker), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tapAt(tester.getCenter(find.byType(ColorPickerArea)));
      await tester.pumpAndSettle();
      expect(requested, isNotNull);
      expect(tester.takeException(), isNull);
    });
  });
}
