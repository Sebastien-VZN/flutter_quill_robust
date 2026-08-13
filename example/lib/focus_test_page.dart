/// Focus transition test page for multiple Quill editors.
///
/// Reproduces the trapped-focus bug on mobile:
/// 1. Type in Editor A
/// 2. Type in the TextField in between
/// 3. Type in Editor B
/// 4. Go back to Editor A
///
/// If the bug is present: cannot type in B after A (focus trapped).
/// If the fix works: smooth transition between all fields.
///
/// Run with: `flutter run -t lib/focus_test_page.dart -d DEVICE_ID`

library;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';

void main() => runApp(const FocusTestApp());

class FocusTestApp extends StatelessWidget {
  const FocusTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quill Focus Test',
      theme: ThemeData.light(useMaterial3: true),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        FlutterQuillLocalizations.delegate,
      ],
      supportedLocales: FlutterQuillLocalizations.supportedLocales,
      home: const FocusTestPage(),
    );
  }
}

class FocusTestPage extends StatefulWidget {
  const FocusTestPage({super.key});

  @override
  State<FocusTestPage> createState() => _FocusTestPageState();
}

class _FocusTestPageState extends State<FocusTestPage> {
  late final QuillController _controllerA;
  late final QuillController _controllerB;
  late final FocusNode _focusNodeA;
  late final FocusNode _focusNodeB;
  late final ScrollController _scrollControllerA;
  late final ScrollController _scrollControllerB;
  final TextEditingController _textFieldController = TextEditingController();

  String _lastFocusChange = 'No focus';

  @override
  void initState() {
    super.initState();
    _controllerA = QuillController.basic();
    _controllerB = QuillController.basic();
    _focusNodeA = FocusNode();
    _focusNodeB = FocusNode();
    _scrollControllerA = ScrollController();
    _scrollControllerB = ScrollController();

    _focusNodeA.addListener(() {
      if (mounted) {
        setState(() {
          _lastFocusChange = _focusNodeA.hasFocus ? 'Editor A has focus' : 'Editor A lost focus';
        });
      }
    });

    _focusNodeB.addListener(() {
      if (mounted) {
        setState(() {
          _lastFocusChange = _focusNodeB.hasFocus ? 'Editor B has focus' : 'Editor B lost focus';
        });
      }
    });
  }

  @override
  void dispose() {
    _controllerA.dispose();
    _controllerB.dispose();
    _focusNodeA.dispose();
    _focusNodeB.dispose();
    _scrollControllerA.dispose();
    _scrollControllerB.dispose();
    _textFieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Multi-Editor Focus Test'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Container(
            width: double.infinity,
            color: Colors.blue.withValues(alpha: 0.1),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('State: $_lastFocusChange', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Editor A ---
              const Text('Editor A', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    QuillSimpleToolbar(controller: _controllerA),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: 150,
                      child: QuillEditor(
                        focusNode: _focusNodeA,
                        scrollController: _scrollControllerA,
                        controller: _controllerA,
                        config: QuillEditorConfig(
                          placeholder: 'Type here (Editor A)...',
                          minHeight: 100,
                          // Fix: unfocus on tap outside to allow
                          // focus transfer on mobile platforms
                          onTapOutside: (_, focusNode) => focusNode.unfocus(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // --- TextField in between ---
              const Text('Standard TextField', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _textFieldController,
                decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Type here (TextField)...'),
              ),

              const SizedBox(height: 24),

              // --- Editor B ---
              const Text('Editor B', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    QuillSimpleToolbar(controller: _controllerB),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: 150,
                      child: QuillEditor(
                        focusNode: _focusNodeB,
                        scrollController: _scrollControllerB,
                        controller: _controllerB,
                        config: QuillEditorConfig(
                          placeholder: 'Type here (Editor B)...',
                          minHeight: 100,
                          onTapOutside: (_, focusNode) => focusNode.unfocus(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // --- Instructions ---
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Test Instructions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    SizedBox(height: 8),
                    Text("1. Type some text in Editor A"),
                    Text("2. Type in the TextField in between"),
                    Text("3. Type in Editor B"),
                    Text("4. Go back to Editor A"),
                    Text("5. Verify each transition works without getting stuck"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
