import "package:flutter_quill/flutter_quill.dart";
import "package:flutter_quill_example/main.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

void main() {
  testWidgets("Example app mounts with toolbar and editor", (tester) async {
    await tester.pumpWidget(const MainApp());
    await tester.pump();

    expect(find.text("Flutter Quill Example"), findsOneWidget, reason: "AppBar title should be visible");
    expect(find.byType(QuillSimpleToolbar), findsOneWidget, reason: "Toolbar should be mounted");
    expect(find.byType(QuillEditor), findsOneWidget, reason: "Editor should be mounted");
  });

  testWidgets("Print Delta button shows SnackBar confirmation", (tester) async {
    await tester.pumpWidget(const MainApp());
    await tester.pump();

    await tester.tap(find.byIcon(Icons.output));
    await tester.pumpAndSettle();

    expect(
      find.text("The JSON Delta has been printed to the console."),
      findsOneWidget,
      reason: "SnackBar should appear after tapping the print button",
    );
  });

  testWidgets("Editor receives focus when tapped", (tester) async {
    await tester.pumpWidget(const MainApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(QuillEditor));
    await tester.pumpAndSettle();

    final editorWidget = tester.widget<QuillEditor>(find.byType(QuillEditor));
    expect(editorWidget.focusNode.hasFocus, isTrue, reason: "Editor should have focus after tap");
  });
}
