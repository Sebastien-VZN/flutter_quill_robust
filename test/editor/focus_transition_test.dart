import "package:flutter_quill/flutter_quill.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

import "../common/utils/quill_test_app.dart";

/// UX test — focus transition between multiple Quill editors.
///
/// Regression test for the trapped-focus bug on mobile platforms.
/// After typing in Editor A, the focus must transfer cleanly to Editor B
/// without A re-acquiring focus (IME ping-pong).
///
/// The fix lives in `raw_editor_state.dart` `_afterFocusChanged()`:
/// on mobile platforms (Android/iOS) we let `openOrCloseConnection()`
/// close the IME connection instead of calling `requestFocus()`.
void main() {
  group("Focus transition between editors", () {
    testWidgets("Both editors mount without error", (tester) async {
      final controllerA = QuillController.basic();
      final controllerB = QuillController.basic();
      final focusA = FocusNode();
      final focusB = FocusNode();
      final scrollA = ScrollController();
      final scrollB = ScrollController();

      await tester.pumpWidget(
        QuillTestApp.withScaffold(
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: 150,
                  child: QuillEditor.basic(controller: controllerA, focusNode: focusA, scrollController: scrollA),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 150,
                  child: QuillEditor.basic(controller: controllerB, focusNode: focusB, scrollController: scrollB),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(QuillEditor), findsNWidgets(2), reason: "Both editors should be mounted");

      focusA.dispose();
      focusB.dispose();
      scrollA.dispose();
      scrollB.dispose();
      controllerA.dispose();
      controllerB.dispose();
    });

    testWidgets("Focus transfers from Editor A to Editor B", (tester) async {
      final controllerA = QuillController.basic();
      final controllerB = QuillController.basic();
      final focusA = FocusNode();
      final focusB = FocusNode();
      final scrollA = ScrollController();
      final scrollB = ScrollController();

      await tester.pumpWidget(
        QuillTestApp.withScaffold(
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: 150,
                  child: QuillEditor.basic(controller: controllerA, focusNode: focusA, scrollController: scrollA),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 150,
                  child: QuillEditor.basic(controller: controllerB, focusNode: focusB, scrollController: scrollB),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      // Tap Editor A
      await tester.tap(find.byType(QuillEditor).first);
      await tester.pumpAndSettle();
      expect(focusA.hasFocus, isTrue, reason: "Editor A should have focus after tap");
      expect(focusB.hasFocus, isFalse, reason: "Editor B should not have focus");

      // Tap Editor B
      await tester.tap(find.byType(QuillEditor).last);
      await tester.pumpAndSettle();

      // The critical assertion: B has focus, A does not
      expect(focusB.hasFocus, isTrue, reason: "Editor B should have focus after tap");
      expect(focusA.hasFocus, isFalse, reason: "Editor A should have lost focus — no ping-pong");

      focusA.dispose();
      focusB.dispose();
      scrollA.dispose();
      scrollB.dispose();
      controllerA.dispose();
      controllerB.dispose();
    });

    testWidgets("Editor A does not re-acquire focus after losing it", (tester) async {
      final controllerA = QuillController.basic();
      final controllerB = QuillController.basic();
      final focusA = FocusNode();
      final focusB = FocusNode();
      final scrollA = ScrollController();
      final scrollB = ScrollController();

      await tester.pumpWidget(
        QuillTestApp.withScaffold(
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: 150,
                  child: QuillEditor.basic(controller: controllerA, focusNode: focusA, scrollController: scrollA),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 150,
                  child: QuillEditor.basic(controller: controllerB, focusNode: focusB, scrollController: scrollB),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      // Focus A then B
      await tester.tap(find.byType(QuillEditor).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(QuillEditor).last);
      await tester.pumpAndSettle();

      // Wait extra frames to detect delayed re-acquisition
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 200));

      expect(focusA.hasFocus, isFalse, reason: "Editor A must not re-acquire focus after transfer to B");
      expect(focusB.hasFocus, isTrue, reason: "Editor B should still have focus");

      focusA.dispose();
      focusB.dispose();
      scrollA.dispose();
      scrollB.dispose();
      controllerA.dispose();
      controllerB.dispose();
    });

    testWidgets("Multiple A->B->A->B focus transitions work", (tester) async {
      final controllerA = QuillController.basic();
      final controllerB = QuillController.basic();
      final focusA = FocusNode();
      final focusB = FocusNode();
      final scrollA = ScrollController();
      final scrollB = ScrollController();

      await tester.pumpWidget(
        QuillTestApp.withScaffold(
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: 150,
                  child: QuillEditor.basic(controller: controllerA, focusNode: focusA, scrollController: scrollA),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 150,
                  child: QuillEditor.basic(controller: controllerB, focusNode: focusB, scrollController: scrollB),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      for (var i = 0; i < 2; i++) {
        // Tap A
        await tester.tap(find.byType(QuillEditor).first);
        await tester.pumpAndSettle();
        expect(focusA.hasFocus, isTrue, reason: "Iteration $i: A should have focus");

        // Tap B
        await tester.tap(find.byType(QuillEditor).last);
        await tester.pumpAndSettle();
        expect(focusB.hasFocus, isTrue, reason: "Iteration $i: B should have focus");
        expect(focusA.hasFocus, isFalse, reason: "Iteration $i: A should have lost focus");
      }

      focusA.dispose();
      focusB.dispose();
      scrollA.dispose();
      scrollB.dispose();
      controllerA.dispose();
      controllerB.dispose();
    });

    testWidgets("Focus transfers from editor to a standard TextField", (tester) async {
      final controller = QuillController.basic();
      final focus = FocusNode();
      final scroll = ScrollController();
      final textController = TextEditingController();

      await tester.pumpWidget(
        QuillTestApp.withScaffold(
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: 150,
                  child: QuillEditor.basic(controller: controller, focusNode: focus, scrollController: scroll),
                ),
                const SizedBox(height: 20),
                TextField(controller: textController),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      // Tap editor
      await tester.tap(find.byType(QuillEditor));
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue, reason: "Editor should have focus after tap");

      // Tap TextField
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();

      expect(focus.hasFocus, isFalse, reason: "Editor should lose focus when TextField is tapped");

      focus.dispose();
      scroll.dispose();
      controller.dispose();
      textController.dispose();
    });
  });
}
