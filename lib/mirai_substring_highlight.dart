/// A Flutter package for highlighting substrings within text.
///
/// This library provides the [SubstringHighlight] widget which allows you to
/// highlight specific substrings within a larger text with custom styling.
///
/// Features:
/// * Character-level substring matching
/// * Case-sensitive and case-insensitive search
/// * Multiple search terms support
/// * Customizable text styles for normal and highlighted text
/// * Word-level matching mode (experimental)
///
/// Example:
/// ```dart
/// SubstringHighlight(
///   text: 'Hello World',
///   term: 'World',
///   textStyle: TextStyle(color: Colors.black),
///   textStyleHighlight: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
/// )
/// ```
library mirai_substring_highlight;

import 'package:flutter/material.dart';

/// Maximum value for integer comparisons in the highlighting algorithm.
const int _kMaxIntValue = 0x7FFFFFFF;

/// Widget that renders a string with sub-string highlighting.
///
/// This widget displays [text] and highlights any occurrences of [term] or [terms]
/// using the [textStyleHighlight] style, while the rest of the text uses [textStyle].
///
/// The search can be case-sensitive or case-insensitive based on the [caseSensitive]
/// parameter. By default, searches are case-insensitive.
///
/// Example:
/// ```dart
/// SubstringHighlight(
///   text: 'Flutter is awesome',
///   term: 'awesome',
///   textStyle: TextStyle(color: Colors.grey),
///   textStyleHighlight: TextStyle(
///     color: Colors.blue,
///     fontWeight: FontWeight.bold,
///   ),
/// )
/// ```
///
/// You can also highlight multiple terms:
/// ```dart
/// SubstringHighlight(
///   text: 'Flutter and Dart are great',
///   terms: ['Flutter', 'Dart'],
///   textStyleHighlight: TextStyle(backgroundColor: Colors.yellow),
/// )
/// ```
///
/// Note: The widget must have a [Directionality] ancestor (usually provided
/// by [MaterialApp] or [WidgetsApp]) as required by the internal [RichText] widget.
class SubstringHighlight extends StatelessWidget {
  const SubstringHighlight({
    super.key,
    this.caseSensitive = false,
    this.maxLines,
    this.overflow = TextOverflow.clip,
    this.term,
    this.terms,
    required this.text,
    this.textAlign = TextAlign.left,
    this.textStyle = const TextStyle(
      color: Colors.black,
    ),
    this.textStyleHighlight = const TextStyle(
      color: Colors.red,
    ),
    this.wordDelimiters = r' .,;?!<>[]~`@#$%^&*()+-=|\/_ ',
    this.words = false, // default is to match substrings (hence the package name!)
  }) : assert(term != null || terms != null, 'Either term or terms must be provided');

  /// Whether the search should be case sensitive.
  ///
  /// When false (default), searches are case-insensitive.
  /// Set to true to require exact case matches.
  final bool caseSensitive;

  /// How visual overflow should be handled.
  ///
  /// Defaults to [TextOverflow.clip]. Other common values include
  /// [TextOverflow.ellipsis] and [TextOverflow.fade].
  final TextOverflow overflow;

  /// The maximum number of lines for the text to span.
  ///
  /// If the text exceeds the given number of lines, it will be truncated
  /// according to [overflow]. If this is 1, text will not wrap.
  /// If null, there is no limit on the number of lines.
  final int? maxLines;

  /// A single search term to highlight within [text].
  ///
  /// Either [term] or [terms] must be provided. If both are provided,
  /// they will be combined.
  final String? term;

  /// Multiple search terms to highlight within [text].
  ///
  /// Either [term] or [terms] must be provided. If both are provided,
  /// they will be combined.
  final List<String>? terms;

  /// The full text to display and search within.
  final String text;

  /// How the text should be aligned horizontally.
  ///
  /// Defaults to [TextAlign.left].
  final TextAlign textAlign;

  /// The style for text that is not highlighted.
  ///
  /// Defaults to black text.
  final TextStyle textStyle;

  /// The style for highlighted text that matches [term] or [terms].
  ///
  /// Defaults to red text.
  final TextStyle textStyleHighlight;

  /// Characters that define word boundaries when [words] is true.
  ///
  /// Only used when [words] is true. These characters mark the boundaries
  /// between words.
  final String wordDelimiters;

  /// Whether to match complete words only.
  ///
  /// When false (default), matches substrings anywhere in the text.
  /// When true, only matches complete words bounded by [wordDelimiters].
  ///
  /// ⚠️ This feature is experimental and may not work perfectly in all cases.
  final bool words;

  @override
  Widget build(BuildContext context) {
    final String textLC = caseSensitive ? text : text.toLowerCase();

    // corner case: if both term and terms array are passed then combine
    final List<String> termList = [term ?? '', ...(terms ?? [])];

    // remove empty search terms ('') because they cause infinite loops
    final List<String> termListLC = termList
        .where((s) => s.isNotEmpty)
        .map((s) => caseSensitive ? s : s.toLowerCase())
        .toList();

    List<InlineSpan> children = [];

    int start = 0;
    int idx = 0; // walks text (string that is searched)
    while (idx < textLC.length) {
      // print('=== idx=$idx');
      nonHighlightAdd(int end) =>
          children.add(TextSpan(text: text.substring(start, end), style: textStyle));

      // find index of term that's closest to current idx position
      int iNearest = -1;
      int idxNearest = _kMaxIntValue;
      for (int i = 0; i < termListLC.length; i++) {
        // print('*** i=$i');
        int at;
        if ((at = textLC.indexOf(termListLC[i], idx)) >= 0) //MAGIC//CORE
        {
          // print('idx=$idx i=$i at=$at => FOUND: ${termListLC[i]}');

          if (words) {
            if (at > 0 &&
                !wordDelimiters.contains(textLC[at - 1])) // is preceding character a delimiter?
            {
              // print('disqualify preceding: idx=$idx i=$i');
              continue; // preceding character isn't delimiter so disqualify
            }

            int followingIdx = at + termListLC[i].length;
            if (followingIdx < textLC.length &&
                !wordDelimiters.contains(
                    textLC[followingIdx])) // is character following the search term a delimiter?
            {
              // print('disqualify following: idx=$idx i=$i');
              continue; // following character isn't delimiter so disqualify
            }
          }

          // print('term #$i found at=$at (${termListLC[i]})');
          if (at < idxNearest) {
            // print('PEG');
            iNearest = i;
            idxNearest = at;
          }
        }
      }

      if (iNearest >= 0) {
        // found one of the terms at or after idx
        // iNearest is the index of the closest term at or after idx that matches

        // print('iNearest=$iNearest @ $idxNearest');
        if (start < idxNearest) {
          // we found a match BUT FIRST output non-highlighted text that comes BEFORE this match
          nonHighlightAdd(idxNearest);
          start = idxNearest;
        }

        // output the match using desired highlighting
        int termLen = termListLC[iNearest].length;
        children.add(
            TextSpan(text: text.substring(start, idxNearest + termLen), style: textStyleHighlight));
        start = idx = idxNearest + termLen;
      } else {
        if (words) {
          idx++;
          nonHighlightAdd(idx);
          start = idx;
        } else {
          // if none match at all (ever!)
          // --or--
          // one or more matches but during this iteration there are NO MORE matches
          // in either case, add reminder of text as non-highlighted text
          nonHighlightAdd(textLC.length);
          break;
        }
      }
    }

    return RichText(
        maxLines: maxLines,
        overflow: overflow,
        text: TextSpan(children: children, style: textStyle),
        textAlign: textAlign,
        textScaler: MediaQuery.textScalerOf(context));
  }
}
