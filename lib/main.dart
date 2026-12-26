import 'package:material_ui/material_ui.dart';

import 'package:yet_another_notes_app/views/canvas.dart';

class Canvas {
  final String id = UniqueKey().toString();
  String title;
  Color color;

  Canvas({required this.title, this.color = Colors.orangeAccent});
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
      ),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const new({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final TextEditingController _canvasTitleController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final List<Canvas> canvases = [
    Canvas(title: 'Canvas 1'),
    Canvas(title: 'Canvas 2', color: Colors.blueAccent),
  ];

  void _addCanvas(String title) {
    setState(() {
      canvases.add(Canvas(title: title));
    });
  }

  void _editCanvas(String id, String newTitle) {
    final canvas = canvases.firstWhere((canvas) => canvas.id == id);
    setState(() {
      canvas.title = newTitle;
    });
  }

  void _deleteCanvas(String id) {
    setState(() {
      canvases.removeWhere((canvas) => canvas.id == id);
    });
  }

  void _openCanvasPage(Canvas canvas) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CanvasPage(canvas: canvas)),
    );
  }

  void addCanvasDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Add Canvas'),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: _canvasTitleController,
            autofocus: true,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a title';
              } else {
                return null;
              }
            },
          ),
        ),
        actions: [
          SimpleDialogOption(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                _addCanvas(_canvasTitleController.text);
                _canvasTitleController.clear();
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
          SimpleDialogOption(
            onPressed: () {
              _canvasTitleController.clear();
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void editCanvasDialog(BuildContext context, Canvas canvas) {
    _canvasTitleController.text = canvas.title;
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Edit Canvas Details'),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: _canvasTitleController,
            autofocus: true,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a title';
              } else {
                return null;
              }
            },
          ),
        ),
        actions: [
          SimpleDialogOption(
            onPressed: () {
              deleteCanvasDialog(context, canvas);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
          SimpleDialogOption(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                _editCanvas(canvas.id, _canvasTitleController.text);
                _canvasTitleController.clear();
                Navigator.pop(context);
              }
            },
            child: const Text('Edit'),
          ),
          SimpleDialogOption(
            onPressed: () {
              _canvasTitleController.clear();
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void deleteCanvasDialog(BuildContext context, Canvas canvas) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Delete Canvas'),
        content: Text('Are you sure you want to delete \'${canvas.title}\'?'),
        actions: [
          SimpleDialogOption(
            onPressed: () {
              _deleteCanvas(canvas.id);
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
        ]
      )
    );
  }

  @override
  void initState() {
    super.initState();

    _canvasTitleController = TextEditingController();
  }

  @override
  void dispose() {
    _canvasTitleController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: canvases.map((canvas) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: GestureDetector(
                key: ValueKey(canvas.id),
                onTap: () => _openCanvasPage(canvas),
                onLongPress: () => editCanvasDialog(context, canvas),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  decoration: BoxDecoration(
                    color: canvas.color.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: Text(
                    canvas.title,
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => addCanvasDialog(context),
        tooltip: 'Add Canvas',
        child: const Icon(Icons.add),
      ),
    );
  }
}
