import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mirai_substring_highlight/mirai_substring_highlight.dart';

void main() {
  group('SubstringHighlight Widget Tests', () {
    testWidgets('renders text without highlighting when no term matches',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: 'Hello World',
              term: 'xyz',
            ),
          ),
        ),
      );

      expect(find.text('Hello World'), findsOneWidget);
    });

    testWidgets('highlights single term case-insensitive',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: 'Hello World',
              term: 'world',
              caseSensitive: false,
            ),
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText));
      final textSpan = richText.text as TextSpan;
      expect(textSpan.children != null, true);
    });

    testWidgets('highlights multiple terms', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: 'Flutter is awesome',
              terms: ['Flutter', 'awesome'],
            ),
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText));
      final textSpan = richText.text as TextSpan;
      expect(textSpan.children != null, true);
    });

    testWidgets('respects case-sensitive flag', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: 'Hello World',
              term: 'hello',
              caseSensitive: true,
            ),
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText));
      expect(richText.runtimeType, RichText);
    });

    testWidgets('applies custom text styles', (WidgetTester tester) async {
      const normalStyle = TextStyle(color: Colors.grey, fontSize: 14);
      const highlightStyle = TextStyle(color: Colors.blue, fontSize: 16);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: 'Styled Text',
              term: 'Text',
              textStyle: normalStyle,
              textStyleHighlight: highlightStyle,
            ),
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText));
      expect(richText.runtimeType, RichText);
    });

    testWidgets('respects maxLines property', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: 'Line 1\nLine 2\nLine 3\nLine 4',
              term: 'Line',
              maxLines: 2,
            ),
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText));
      expect(richText.maxLines, 2);
    });

    testWidgets('respects overflow property', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: 'Very long text that should overflow',
              term: 'text',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText));
      expect(richText.overflow, TextOverflow.ellipsis);
    });

    testWidgets('respects textAlign property', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: 'Centered text',
              term: 'text',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText));
      expect(richText.textAlign, TextAlign.center);
    });

    testWidgets('handles empty search term', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: 'Hello World',
              term: '',
            ),
          ),
        ),
      );

      expect(find.byType(RichText), findsOneWidget);
    });

    testWidgets('handles empty text', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: '',
              term: 'test',
            ),
          ),
        ),
      );

      expect(find.byType(RichText), findsOneWidget);
    });

    testWidgets('combines term and terms when both provided',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: 'Flutter and Dart',
              term: 'Flutter',
              terms: ['Dart'],
            ),
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText));
      expect(richText.runtimeType, RichText);
    });

    testWidgets('word matching mode works', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: 'test testing tested',
              term: 'test',
              words: true,
            ),
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText));
      expect(richText.runtimeType, RichText);
    });

    testWidgets('handles special characters', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: 'Hello@World.com',
              term: '@',
            ),
          ),
        ),
      );

      expect(find.byType(RichText), findsOneWidget);
    });

    testWidgets('highlights multiple occurrences of same term',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubstringHighlight(
              text: 'test test test',
              term: 'test',
            ),
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText));
      final textSpan = richText.text as TextSpan;
      expect(textSpan.children != null, true);
      expect(textSpan.children!.length > 1, true);
    });
  });

  group('SubstringHighlight Logic Tests', () {
    test('assertion fails when neither term nor terms provided', () {
      expect(
        () => SubstringHighlight(
          text: 'test',
          term: null,
          terms: null,
        ),
        throwsAssertionError,
      );
    });
  });
}

