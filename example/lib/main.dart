import 'package:flutter/material.dart';
import 'package:mirai_substring_highlight/mirai_substring_highlight.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Substring Highlight Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const SubstringHighlightDemo(),
    );
  }
}

class SubstringHighlightDemo extends StatefulWidget {
  const SubstringHighlightDemo({super.key});

  @override
  State<SubstringHighlightDemo> createState() => _SubstringHighlightDemoState();
}

class _SubstringHighlightDemoState extends State<SubstringHighlightDemo> {
  final TextEditingController _textController = TextEditingController(
    text: 'Flutter is an open-source UI software development kit created by Google. '
        'It is used to develop cross platform applications for Android, iOS, Linux, macOS, '
        'Windows, and the web from a single codebase.',
  );
  final TextEditingController _searchController = TextEditingController(text: 'flutter');
  
  bool caseSensitive = false;
  bool wordMode = false;
  Color highlightColor = Colors.yellow;
  Color textColor = Colors.black87;

  @override
  void dispose() {
    _textController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Substring Highlight Demo'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text input
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: 'Text to display',
                border: OutlineInputBorder(),
                helperText: 'Enter the text you want to display',
              ),
              maxLines: 5,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            // Search input
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search term',
                border: OutlineInputBorder(),
                helperText: 'Enter the term to highlight',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            // Options
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Options',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      title: const Text('Case Sensitive'),
                      subtitle: const Text('Match exact case'),
                      value: caseSensitive,
                      onChanged: (value) => setState(() => caseSensitive = value),
                    ),
                    SwitchListTile(
                      title: const Text('Word Mode'),
                      subtitle: const Text('Match whole words only (Experimental)'),
                      value: wordMode,
                      onChanged: (value) => setState(() => wordMode = value),
                    ),
                    const Divider(),
                    ListTile(
                      title: const Text('Highlight Color'),
                      trailing: CircleAvatar(
                        backgroundColor: highlightColor,
                        radius: 16,
                      ),
                      onTap: () => _showColorPicker(true),
                    ),
                    ListTile(
                      title: const Text('Text Color'),
                      trailing: CircleAvatar(
                        backgroundColor: textColor,
                        radius: 16,
                      ),
                      onTap: () => _showColorPicker(false),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Result
            Text(
              'Result:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Card(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                child: _searchController.text.isEmpty
                    ? Text(
                        _textController.text,
                        style: TextStyle(color: textColor, fontSize: 16),
                      )
                    : SubstringHighlight(
                        text: _textController.text,
                        term: _searchController.text,
                        caseSensitive: caseSensitive,
                        words: wordMode,
                        textStyle: TextStyle(
                          color: textColor,
                          fontSize: 16,
                        ),
                        textStyleHighlight: TextStyle(
                          backgroundColor: highlightColor,
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // Examples section
            Text(
              'Quick Examples:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            _buildExampleCard(
              'Email Highlighting',
              'Contact us at support@example.com or sales@company.org',
              '@',
              Colors.blue.shade100,
            ),
            const SizedBox(height: 8),
            _buildExampleCard(
              'Code Highlighting',
              'function calculateTotal(price, tax) { return price + tax; }',
              'price',
              Colors.green.shade100,
            ),
            const SizedBox(height: 8),
            _buildExampleCard(
              'Multiple Matches',
              'The quick brown fox jumps over the lazy dog',
              'the',
              Colors.orange.shade100,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExampleCard(String title, String text, String term, Color highlightColor) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SubstringHighlight(
              text: text,
              term: term,
              caseSensitive: false,
              textStyle: const TextStyle(color: Colors.black87),
              textStyleHighlight: TextStyle(
                backgroundColor: highlightColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showColorPicker(bool isHighlight) {
    final colors = [
      Colors.yellow,
      Colors.orange,
      Colors.blue.shade200,
      Colors.green.shade200,
      Colors.pink.shade200,
      Colors.purple.shade200,
      Colors.red.shade200,
      Colors.teal.shade200,
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Choose ${isHighlight ? 'Highlight' : 'Text'} Color'),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: colors.map((color) {
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isHighlight) {
                    highlightColor = color;
                  } else {
                    textColor = color == Colors.yellow ? Colors.black87 : color.withOpacity(0.8);
                  }
                });
                Navigator.pop(context);
              },
              child: CircleAvatar(
                backgroundColor: color,
                radius: 24,
              ),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

