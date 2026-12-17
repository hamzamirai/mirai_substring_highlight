# mirai_substring_highlight Example

This example demonstrates the various features of the `mirai_substring_highlight` package.

## Features Demonstrated

- **Interactive Demo**: Modify text and search terms in real-time
- **Case Sensitivity Toggle**: Switch between case-sensitive and case-insensitive search
- **Word Mode**: Toggle between substring and whole-word matching
- **Custom Styling**: Choose different colors for highlights and text
- **Multiple Examples**: See various use cases in action

## Running the Example

To run this example:

```bash
cd example
flutter run
```

## What You'll See

The example app includes:

1. **Interactive Text Editor**: Enter any text you want to search within
2. **Search Input**: Type terms to highlight in the text
3. **Configuration Options**:
   - Case-sensitive matching
   - Word-only matching (experimental)
   - Custom color selection for both text and highlights
4. **Quick Examples**: Pre-built examples showing:
   - Email highlighting
   - Code keyword highlighting
   - Multiple match scenarios

## Code Snippets

### Basic Usage

```dart
SubstringHighlight(
  text: 'Hello World',
  term: 'World',
  textStyleHighlight: TextStyle(
    backgroundColor: Colors.yellow,
    fontWeight: FontWeight.bold,
  ),
)
```

### Multiple Terms

```dart
SubstringHighlight(
  text: 'Flutter and Dart are great',
  terms: ['Flutter', 'Dart'],
  caseSensitive: false,
  textStyleHighlight: TextStyle(
    color: Colors.blue,
    fontWeight: FontWeight.bold,
  ),
)
```

### Case-Sensitive Search

```dart
SubstringHighlight(
  text: 'Hello hello HELLO',
  term: 'Hello',
  caseSensitive: true,
  textStyleHighlight: TextStyle(backgroundColor: Colors.yellow),
)
```

## Learn More

Check out the [main package README](../README.md) for complete documentation.
