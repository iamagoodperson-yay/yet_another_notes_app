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

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late final TextEditingController _contentController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  List<Snippet> snippets = [Snippet(contentMarkdown: "Hello World!", xPosition: 50, yPosition: 50)];

  void _addSnippet() {
    setState(() {
      snippets.add(Snippet(contentMarkdown: _contentController.text, xPosition: 100, yPosition: 100));
    });
    _contentController.clear();
  }

  void addSnippetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Add Snippet'),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _contentController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Content',
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          SimpleDialogOption(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                _addSnippet();
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          )
        ]
      )
    );
  }

  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController();

  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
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
            return SnippetWidget(
              id: snippet.id,
              contentMarkdown: snippet.contentMarkdown,
              imageUrl: snippet.imageUrl,
              positionX: snippet.xPosition,
              positionY: snippet.yPosition,
            );
          }).toList()
        )
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => addSnippetDialog(context),
        tooltip: 'Add snippet',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class SnippetWidget extends StatefulWidget {
  final String? id;
  final String contentMarkdown;
  final String? imageUrl;
  final double positionX;
  final double positionY;

  const new({
    super.key,
    required this.id,
    required this.contentMarkdown,
    required this.imageUrl,
    required this.positionX,
    required this.positionY
  });

  @override
  State<SnippetWidget> createState() => _SnippetWidgetState();
}

class _SnippetWidgetState extends State<SnippetWidget> {
  late String? id;
  late String contentMarkdown;
  late String? imageUrl;
  late double positionX;
  late double positionY;

  @override
  void initState() {
    super.initState();

    id = widget.id;
    contentMarkdown = widget.contentMarkdown;
    imageUrl = widget.imageUrl;
    positionX = widget.positionX;
    positionY = widget.positionY;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Positioned(
      left: positionX,
      top: positionY,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            positionX += details.delta.dx;
            positionY += details.delta.dy;
            positionX = positionX.clamp(0.0, width - context.size!.width);
            positionY = positionY.clamp(0.0, height - 100);
          });
        },
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // if (imageUrl != null) Image.network(imageUrl!),
                if (imageUrl != null) Text(imageUrl!),
                Text(contentMarkdown),
              ],
            ),
          ),
        ),
      ),
    );
  }
}