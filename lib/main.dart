import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class Snippet {
  final String id = DateTime.timestamp().toString();
  String contentMarkdown;
  String? imageUrl;

  double xPosition;
  double yPosition;

  Snippet({required this.contentMarkdown, this.imageUrl, required this.xPosition, required this.yPosition});
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yet Another Notes App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      home: const MyHomePage(),
    );
  }
}

class SnippetView extends StatelessWidget {
  final String? id;
  final String contentMarkdown;
  final String? imageUrl;

  const SnippetView({super.key, required this.contentMarkdown, this.imageUrl, this.id});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 200,
          minHeight: 100,
        ),
        child: Card(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(contentMarkdown),
            ],
          ),
        ),
      );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Snippet> snippets = [Snippet(contentMarkdown: "Hello World!", xPosition: 50, yPosition: 50)];

  void _addSnippet() {

  }  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Yet another notes app"),
      ),
      body: Center(
        child: Stack(
          children: snippets.map((snippet) {
            return Positioned(
              left: snippet.xPosition,
              top: snippet.yPosition,
              child: SnippetView(
                contentMarkdown: snippet.contentMarkdown,
                imageUrl: snippet.imageUrl,
                id: snippet.id,
              ),
            );
          }).toList()
        )
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addSnippet,
        tooltip: 'Add snippet',
        child: const Icon(Icons.add),
      ),
    );
  }
}
