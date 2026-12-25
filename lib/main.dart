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
  final List<Canvas> canvases = [
    Canvas(title: 'Canvas 1'),
    Canvas(title: 'Canvas 2', color: Colors.blueAccent),
  ];

  void addCanvas() {
    setState(() {
      canvases.add(Canvas(title: 'Canvas ${canvases.length + 1}'));
    });
  }

  void openCanvasPage(Canvas canvas) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CanvasPage(canvas: canvas)),
    );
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
              child: TextButton(
                key: ValueKey(canvas.id),
                onPressed: () => openCanvasPage(canvas),
                style: TextButton.styleFrom(
                  backgroundColor: canvas.color.withValues(alpha: 0.8),
                ),
                child: Text(
                  canvas.title,
                  style: TextStyle(
                    color: Colors.black,
                  )
                )
              ),
            );
          }).toList()
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addCanvas,
        tooltip: 'Add Canvas',
        child: const Icon(Icons.add)
      )
    );
  }
}