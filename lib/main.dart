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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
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

  List<Snippet> snippets = [];

  void _addSnippet(String contentMarkdown) {
    final x = MediaQuery.of(context).size.width / 2;
    setState(() {
      snippets.add(Snippet(contentMarkdown: contentMarkdown, xPosition: x, yPosition: 0));
    });
  }

  void _editSnippet(String id, String contentMarkdown) {
    final snippet = snippets.firstWhere((snippet) => snippet.id == id);
    setState(() {
      snippet.contentMarkdown = contentMarkdown;
    });
  }

  void _deleteSnippet(String id) {
    setState(() {
      snippets.removeWhere((snippet) => snippet.id == id);
    });
  }

  void onPanDown(Snippet snippet) {
    setState(() {
      snippets.removeWhere((s) => s.id == snippet.id);
      snippets.add(snippet);
    });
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
                _addSnippet(_contentController.text);
                _contentController.clear();
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
          SimpleDialogOption(
            onPressed: () {
              _contentController.clear();
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          )
        ]
      )
    );
  }

  void editSnippetDialog(BuildContext context, Snippet snippet) {
    _contentController.text = snippet.contentMarkdown;
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Edit Snippet'),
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
                _editSnippet(snippet.id, _contentController.text);
                _contentController.clear();
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
          SimpleDialogOption(
            onPressed: () {
              _contentController.clear();
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          )
        ]
      )
    );
  }

  void deleteSnippetDialog(BuildContext context, Snippet snippet) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Delete Snippet'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
              Text('Are you sure you want to delete this snippet?:'),
              SnippetWidget(
                snippet: snippet,
                active: false
              )
            ]
          ),
        actions: [
          SimpleDialogOption(
            onPressed: () {
              _deleteSnippet(snippet.id);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel')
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
      body: Stack(
        children: [
          Stack(
            children: snippets.map((snippet) {
              return SnippetWidget(
                key: ValueKey(snippet.id),
                snippet: snippet,
                active: true,
                onPanDown: (snippet) => onPanDown(snippet),
                editSnippetDialog: (context, snippet) => editSnippetDialog(context, snippet),
                deleteSnippetDialog: (context, snippet) => deleteSnippetDialog(context, snippet)
              );
            }).toList()
          ),
          IgnorePointer(
            child: Container(
              padding: const EdgeInsets.all(16.0),
              color: Theme.of(context).colorScheme.inversePrimary.withValues(alpha: 0.4),
              child: Text(
                'Yet Another Notes App',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold
                ),
              ),
            ),
          ),
        ]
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
  final Snippet snippet;
  final bool active;

  final void Function(Snippet)? onPanDown;
  final void Function(BuildContext, Snippet)? editSnippetDialog;
  final void Function(BuildContext, Snippet)? deleteSnippetDialog;

  const SnippetWidget({
    super.key,
    required this.snippet,
    required this.active,
    this.onPanDown,
    this.editSnippetDialog,
    this.deleteSnippetDialog,
  });

  @override
  State<SnippetWidget> createState() => _SnippetWidgetState();
}

class _SnippetWidgetState extends State<SnippetWidget> {
  late Snippet snippet;
  late bool active;

  late void Function(Snippet)? onPanDown;
  late void Function(BuildContext, Snippet)? editSnippetDialog;
  late void Function(BuildContext, Snippet)? deleteSnippetDialog;

  @override
  void initState() {
    super.initState();

    snippet = widget.snippet;
    active = widget.active;
    if (active) {
      onPanDown = widget.onPanDown;
      editSnippetDialog = widget.editSnippetDialog;
      deleteSnippetDialog = widget.deleteSnippetDialog;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (active) {
      final width = MediaQuery.of(context).size.width;
      final height = MediaQuery.of(context).size.height;

      return Positioned(
        left: snippet.xPosition,
        top: snippet.yPosition,
        child: GestureDetector(
          onTap: () => editSnippetDialog!(context, snippet),
          onLongPress: () => deleteSnippetDialog!(context, snippet),
          onPanDown: (_) => onPanDown!(snippet),
          onPanUpdate: (details) {
            setState(() {
              snippet.xPosition += details.delta.dx;
              snippet.yPosition += details.delta.dy;
              snippet.xPosition = snippet.xPosition.clamp(0.0, width - context.size!.width);
              snippet.yPosition = snippet.yPosition.clamp(0.0, height - context.size!.height);
            });
          },
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // if (imageUrl != null) Image.network(imageUrl!),
                  if (snippet.imageUrl != null) Text(snippet.imageUrl!),
                  Text(snippet.contentMarkdown),
                ],
              ),
            ),
          ),
        ),
      );
    } else {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // if (imageUrl != null) Image.network(imageUrl!),
              if (snippet.imageUrl != null) Text(snippet.imageUrl!),
              Text(snippet.contentMarkdown),
            ],
          ),
        ),
      );
    }
  }
}