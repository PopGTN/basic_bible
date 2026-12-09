import 'package:basic_bible/src/features/annotations/models/tag_catalog.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/annotations/presentation/tag_input_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

TagCatalog _catalog(List<List<String>> notes) => TagCatalog.fromAnnotations([
  for (final labels in notes)
    UserAnnotation(
      type: UserAnnotationType.note,
      primaryVerse: const AnnotationVerseLink(
        bookId: 'JHN',
        chapter: 3,
        verse: 16,
        translationId: 'kjv',
        translationName: 'KJV',
      ),
      noteText: 'note',
      labels: labels,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    ),
]);

/// Holds the tags the way the note editor does, so the field is exercised as
/// a controlled widget.
class _Harness extends StatefulWidget {
  const _Harness({required this.catalog, this.initialTags = const []});

  final TagCatalog catalog;
  final List<String> initialTags;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late List<String> tags = widget.initialTags;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TagInputField(
                tags: tags,
                catalog: widget.catalog,
                labelText: 'Labels',
                hintText: 'Add a label',
                onChanged: (next) => setState(() => tags = next),
              ),
              const TextField(key: Key('other-field')),
            ],
          ),
        ),
      ),
    );
  }
}

List<String> _tagsOf(WidgetTester tester) =>
    tester.state<_HarnessState>(find.byType(_Harness)).tags;

Finder get _input => find.descendant(
  of: find.byType(TagInputField),
  matching: find.byType(TextField),
);

Finder _suggestion(String tag) =>
    find.widgetWithText(ListTile, tag, skipOffstage: false);

void main() {
  final catalog = _catalog([
    ['christian living', 'prayer'],
    ['christian living'],
    ['Christmas'],
  ]);

  testWidgets('shows the note\'s tags as chips that can be removed', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(catalog: catalog, initialTags: const ['prayer', 'faith']),
    );

    expect(find.widgetWithText(InputChip, 'prayer'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'faith'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(InputChip, 'prayer'),
        matching: find.byIcon(Icons.clear),
      ),
    );
    await tester.pump();

    expect(_tagsOf(tester), ['faith']);
  });

  testWidgets('suggests previously used tags while typing', (tester) async {
    await tester.pumpWidget(_Harness(catalog: catalog));

    await tester.enterText(_input, 'chr');
    await tester.pump();

    expect(_suggestion('christian living'), findsOneWidget);
    expect(_suggestion('Christmas'), findsOneWidget);
    expect(_suggestion('prayer'), findsNothing);

    await tester.tap(_suggestion('christian living'));
    await tester.pump();

    expect(_tagsOf(tester), ['christian living']);
    expect(tester.widget<TextField>(_input).controller!.text, isEmpty);
    expect(_suggestion('Christmas'), findsNothing, reason: 'list closes');
  });

  testWidgets('does not suggest tags already on the note', (tester) async {
    await tester.pumpWidget(
      _Harness(catalog: catalog, initialTags: const ['Christian Living']),
    );

    await tester.enterText(_input, 'chr');
    await tester.pump();

    expect(_suggestion('christian living'), findsNothing);
    expect(_suggestion('Christmas'), findsOneWidget);
  });

  testWidgets('a tag picked, removed and picked again is added again', (
    tester,
  ) async {
    await tester.pumpWidget(_Harness(catalog: catalog));

    await tester.enterText(_input, 'pray');
    await tester.pump();
    await tester.tap(_suggestion('prayer'));
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(InputChip, 'prayer'),
        matching: find.byIcon(Icons.clear),
      ),
    );
    await tester.pump();
    expect(_tagsOf(tester), isEmpty);

    await tester.enterText(_input, 'pray');
    await tester.pump();
    await tester.tap(_suggestion('prayer'));
    await tester.pump();

    expect(_tagsOf(tester), ['prayer']);
  });

  testWidgets('Enter adds a new tag and keeps the field focused', (
    tester,
  ) async {
    await tester.pumpWidget(_Harness(catalog: catalog));

    await tester.enterText(_input, '  new   tag ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(_tagsOf(tester), ['new tag']);
    expect(tester.widget<TextField>(_input).focusNode!.hasFocus, isTrue);
  });

  testWidgets('reuses the existing spelling of a known tag', (tester) async {
    await tester.pumpWidget(_Harness(catalog: catalog));

    await tester.enterText(_input, 'CHRISTIAN LIVING');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(_tagsOf(tester), ['christian living']);
  });

  testWidgets('ignores a tag that is already on the note', (tester) async {
    await tester.pumpWidget(
      _Harness(catalog: catalog, initialTags: const ['faith']),
    );

    await tester.enterText(_input, 'Faith');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(_tagsOf(tester), ['faith']);
  });

  testWidgets('a comma completes a tag; pasted lists add every tag', (
    tester,
  ) async {
    await tester.pumpWidget(_Harness(catalog: catalog));

    await tester.enterText(_input, 'hope,');
    await tester.pump();
    expect(_tagsOf(tester), ['hope']);
    expect(tester.widget<TextField>(_input).controller!.text, isEmpty);

    await tester.enterText(_input, 'faith, love ,  joy');
    await tester.pump();
    expect(_tagsOf(tester), ['hope', 'faith', 'love']);
    expect(tester.widget<TextField>(_input).controller!.text, 'joy');
  });

  testWidgets('Backspace in an empty field removes the last tag', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(catalog: catalog, initialTags: const ['faith', 'hope']),
    );
    await tester.tap(_input);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(_tagsOf(tester), ['faith']);

    await tester.enterText(_input, 'x');
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(_tagsOf(tester), ['faith'], reason: 'text was not empty');
  });

  testWidgets('leaving the field keeps a typed but unconfirmed tag', (
    tester,
  ) async {
    await tester.pumpWidget(_Harness(catalog: catalog));

    await tester.enterText(_input, 'grace');
    await tester.pump(); // no suggestions for "grace": the list closes
    await tester.tap(find.byKey(const Key('other-field')));
    await tester.pump();

    expect(_tagsOf(tester), ['grace']);
    expect(tester.widget<TextField>(_input).controller!.text, isEmpty);
  });
}
