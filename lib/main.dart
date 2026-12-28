import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:yet_another_notes_app/views/canvas.dart';

class Canvas {
  String id;
  String title;
  Color color;

  Canvas({required this.id, required this.title, required this.color});
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const new({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Color themeColor = Colors.orange;

  void colorCallback(Color newThemeColor) {
    setState(() {
      themeColor = newThemeColor;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: themeColor),
      ),
      home: HomePage(
        themeColor: themeColor,
        themeColorCallback: colorCallback
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final Color themeColor;
  final void Function(Color) themeColorCallback;

  const HomePage({
    super.key,
    required this.themeColor,
    required this.themeColorCallback
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Color themeColor;
  late void Function(Color) themeColorCallback;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _canvasTitleController;
  Color? _selectedColor;

  List<Canvas> canvases = [];

  void _addCanvas(String title, Color color) {
    setState(() {
      canvases.add(Canvas(id: UniqueKey().toString(), title: title, color: color));
    });
    _save();
  }

  void _editCanvas(String id, String newTitle, Color newColor) {
    final canvas = canvases.firstWhere((canvas) => canvas.id == id);
    setState(() {
      canvas.title = newTitle;
      canvas.color = newColor;
    });
    _save();
  }

  void _deleteCanvas(String id) {
    setState(() {
      canvases.removeWhere((canvas) => canvas.id == id);
    });
    _save();
  }

  void _resetState() {
    setState(() {
      _canvasTitleController.clear();
      _selectedColor = null;
    });
  }

  void _openCanvasPage(Canvas canvas) {
    themeColorCallback(canvas.color);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CanvasPage(canvas: canvas)),
    );
  }

  Form canvasForm(StateSetter setDialogState) {
    final List<Color> colorList = [
      Colors.redAccent,
      Colors.orangeAccent,
      Colors.yellowAccent,
      Colors.greenAccent,
      Colors.blueAccent,
      Colors.purpleAccent,
      Colors.deepPurpleAccent,
    ];
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _canvasTitleController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Canvas Title',
            ),
            autofocus: true,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a title';
              } else {
                return null;
              }
            },
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Background color:'),
              ...colorList.map((color) => IconButton(
                color: color.withValues(alpha: 0.8),
                onPressed: ()  {
                  setDialogState(() {
                    if (_selectedColor == color) {
                      _selectedColor = null;
                    } else {
                      _selectedColor = color;
                    }
                  });
                },
                isSelected: _selectedColor == color,
                selectedIcon: const Icon(Icons.circle_outlined),
                icon: const Icon(Icons.circle),
              )),
            ]
          ),
        ]
      ),
    );
  }

  void addCanvasDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) => AlertDialog(
          title: const Text('Add Canvas'),
          content: canvasForm(setDialogState),
          actions: [
            SimpleDialogOption(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  if (_selectedColor == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select a background color')),
                    );
                  } else {
                    _addCanvas(_canvasTitleController.text, _selectedColor!);
                    _resetState();
                    Navigator.pop(context);
                  }
                }
              },
              child: const Text('Add'),
            ),
            SimpleDialogOption(
              onPressed: () {
                _resetState();
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }

  void editCanvasDialog(BuildContext context, Canvas canvas) {
    _canvasTitleController.text = canvas.title;
    _selectedColor = canvas.color;
    showDialog(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) => AlertDialog(
          title: const Text('Edit Canvas Details'),
          content: canvasForm(setDialogState),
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
                  if (_selectedColor == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select a background color')),
                    );
                  } else {
                    _editCanvas(canvas.id, _canvasTitleController.text, _selectedColor!);
                    _resetState();
                    Navigator.pop(context);
                  }
                }
              },
              child: const Text('Save'),
            ),
            SimpleDialogOption(
              onPressed: () {
                _resetState();
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
          ],
        ),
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

  void _load() async {
    final prefs = await SharedPreferences.getInstance();
    final canvasStrings = prefs.getStringList('canvases');
    if (canvasStrings != null) {
      setState(() {
        final canvasList = canvasStrings.map((canvasString) {
          final canvasMap = jsonDecode(canvasString);
          return Canvas(
            id: canvasMap['id'],
            title: canvasMap['title'],
            color: Color(canvasMap['color']),
          );
        }).toList();
        canvases = canvasList;
      });
    }
  }

  void _save() async {
    final prefs = await SharedPreferences.getInstance();
    final canvasList = canvases.map((canvas) => jsonEncode({
      'id' : canvas.id,
      'title' : canvas.title,
      'color' : canvas.color.toARGB32(),
    })).toList();
    await prefs.setStringList('canvases', canvasList);
  }

  @override
  void initState() {
    super.initState();

    themeColor = widget.themeColor;
    themeColorCallback = widget.themeColorCallback;
    _canvasTitleController = TextEditingController();
    _load();
  }

  @override
  void dispose() {
    _canvasTitleController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Wrap(
        alignment: WrapAlignment.center,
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
                  color: canvas.color.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                width: size.width * 0.25,
                height: size.height * 0.5,
                child: Center(
                  child: Text(
                    canvas.title,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => addCanvasDialog(context),
        tooltip: 'Add Canvas',
        child: const Icon(Icons.add),
      ),
    );
  }
}
