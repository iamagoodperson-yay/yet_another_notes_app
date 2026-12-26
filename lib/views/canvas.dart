import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import 'package:yet_another_notes_app/main.dart';

class Snippet {
  final String id = UniqueKey().toString();
  String contentMarkdown;
  String? imageUrl;

  double xPosition;
  double yPosition;

  double width;
  double height;

  Snippet({
    required this.contentMarkdown,
    this.imageUrl,
    required this.xPosition,
    required this.yPosition,
    required this.width,
    required this.height,
  });
}

class CanvasPage extends StatefulWidget {
  final Canvas canvas;

  const CanvasPage({super.key, required this.canvas});

  @override
  State<CanvasPage> createState() => _CanvasPageState();
}

class _CanvasPageState extends State<CanvasPage> {
  late final TextEditingController _contentController;

  late final Canvas canvas;
  List<Snippet> snippets = [];

  void _addSnippet(String contentMarkdown) {
    final xPos = MediaQuery.of(context).size.width / 2;
    setState(() {
      snippets.add(
        Snippet(
          contentMarkdown: contentMarkdown,
          xPosition: xPos,
          yPosition: 50,
          width: -1,
          height: -1,
        ),
      );
    });

    _save();
  }

  void _editSnippet(String id, String contentMarkdown) {
    final snippet = snippets.firstWhere((snippet) => snippet.id == id);
    setState(() {
      snippet.contentMarkdown = contentMarkdown;
    });

    _save();
  }

  void _deleteSnippet(String id) => setState(() {
    snippets.removeWhere((snippet) => snippet.id == id);

    _save();
  });

  void onPanDown(Snippet snippet) => setState(() {
    snippets.removeWhere((s) => s.id == snippet.id);
    snippets.add(snippet);
  });

  void onBackPressed() {
    Navigator.pop(context);
  }

  Column snippetForm(StateSetter setDialogState) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: _contentController,
        autofocus: true,
        keyboardType: TextInputType.multiline,
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          labelText: 'Content',
        ),
        minLines: 3,
        maxLines: 10,
        onChanged: (value) => setDialogState(() {}),
      ),
      if (_contentController.text.isNotEmpty)
        Center(
          child: SnippetWidget(
            snippet: Snippet(
              contentMarkdown: _contentController.text,
              xPosition: 0,
              yPosition: 0,
              width: -1,
              height: -1,
            ),
            preview: false,
          ),
        ),
    ],
  );

  void addSnippetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) =>
            AlertDialog(
              title: const Text('Add Snippet'),
              content: snippetForm(setDialogState),
              actions: [
                SimpleDialogOption(
                  onPressed: () {
                    if (_contentController.text.trim().isNotEmpty) {
                      _addSnippet(_contentController.text);
                      _contentController.clear();
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Add'),
                ),
                SimpleDialogOption(
                  onPressed: () {
                    _contentController.clear();
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
              ],
            ),
      ),
    );
  }

  void editSnippetDialog(BuildContext context, Snippet snippet) {
    _contentController.text = snippet.contentMarkdown;
    showDialog(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) =>
            AlertDialog(
              title: const Text('Edit Snippet'),
              content: snippetForm(setDialogState),
              actions: [
                SimpleDialogOption(
                  onPressed: () {
                    if (_contentController.text.trim().isNotEmpty) {
                      _editSnippet(snippet.id, _contentController.text);
                      _contentController.clear();
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Save'),
                ),
                SimpleDialogOption(
                  onPressed: () {
                    _contentController.clear();
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
              ],
            ),
      ),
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
            const Text('Are you sure you want to delete this snippet:'),
            SnippetWidget(snippet: snippet, preview: false),
          ],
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
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void tipsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Tips'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            MarkdownBody(
              data: '''
- Tap on a snippet to edit it.
- Drag a snippet to move it around.
- Drag the bottom right corner of a snippet to resize it.
- Double tap on a snippet to reset its size.
- Long press on a snippet to delete it.
''',
            ),
          ],
        ),
        actions: [
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _load() async {
    final prefs = await SharedPreferences.getInstance();
    final snippetStrings = prefs.getStringList(canvas.id) ?? [];
    setState(() {
      final snippetList = snippetStrings.map((snippetString) {
        final snippetMap = jsonDecode(snippetString);
        return Snippet(
          contentMarkdown: snippetMap['contentMarkdown'],
          imageUrl: snippetMap['imageUrl'],
          xPosition: snippetMap['xPosition'],
          yPosition: snippetMap['yPosition'],
          width: snippetMap['width'],
          height: snippetMap['height'],
        );
      }).toList();
      snippets = snippetList;
    });
  }

  void _save() async {
    final prefs = await SharedPreferences.getInstance();
    final snippetStrings = snippets
        .map(
          (snippet) => jsonEncode({
            'contentMarkdown': snippet.contentMarkdown,
            'imageUrl': snippet.imageUrl,
            'xPosition': snippet.xPosition,
            'yPosition': snippet.yPosition,
            'width': snippet.width,
            'height': snippet.height,
          }),
        )
        .toList();
    await prefs.setStringList(
      canvas.id,
      snippetStrings,
    ); // change to canvas_(kono canvas ID)
  }

  @override
  void initState() {
    super.initState();

    canvas = widget.canvas;
    _contentController = TextEditingController();
    _load();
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
                preview: true,
                onPanDown: (snippet) => onPanDown(snippet),
                onPanEnd: () => _save(),
                editSnippetDialog: (context, snippet) =>
                    editSnippetDialog(context, snippet),
                deleteSnippetDialog: (context, snippet) =>
                    deleteSnippetDialog(context, snippet),
              );
            }).toList(),
          ),
          IgnorePointer(
            child: Container(
              padding: const EdgeInsets.all(16.0),
              color: canvas.color.withValues(alpha: 0.4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () {}, // for alignment purposes only
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.transparent,
                    ),
                  ),
                  Padding(padding: const EdgeInsets.only(left: 8.0)),
                  Text(
                    canvas.title,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16.0,
            top: 16.0,
            child: IconButton(
              onPressed: onBackPressed,
              icon: const Icon(Icons.arrow_back),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.max,
          children: [
            FloatingActionButton(
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              backgroundColor: Theme.of(context).colorScheme.primary,
              onPressed: () => tipsDialog(context),
              tooltip: 'Tips',
              child: const Icon(Icons.info_outline),
            ),
            FloatingActionButton(
              onPressed: () => addSnippetDialog(context),
              tooltip: 'Add snippet',
              child: const Icon(Icons.add),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class SnippetWidget extends StatefulWidget {
  final Snippet snippet;
  final bool preview;

  final void Function(Snippet)? onPanDown;
  final void Function()? onPanEnd;
  final void Function(BuildContext, Snippet)? editSnippetDialog;
  final void Function(BuildContext, Snippet)? deleteSnippetDialog;

  const SnippetWidget({
    super.key,
    required this.snippet,
    required this.preview,
    this.onPanDown,
    this.onPanEnd,
    this.editSnippetDialog,
    this.deleteSnippetDialog,
  });

  @override
  State<SnippetWidget> createState() => _SnippetWidgetState();
}

class _SnippetWidgetState extends State<SnippetWidget> {
  late Snippet snippet;
  late bool preview;

  late void Function(Snippet)? onPanDown;
  late void Function()? onPanEnd;
  late void Function(BuildContext, Snippet)? editSnippetDialog;
  late void Function(BuildContext, Snippet)? deleteSnippetDialog;

  final GlobalKey _containerKey = GlobalKey();
  var cursor = SystemMouseCursors.basic;
  bool grabbing = false;

  void _resetSnippet() {
    setState(() {
      snippet.width = -1;
      snippet.height = -1;
    });
  }

  void _onScale(double dx, double dy) {
    if (preview) return;
    if (snippet.width == -1 || snippet.height == -1) {
      setState(() {
        final RenderBox box =
            _containerKey.currentContext!.findRenderObject() as RenderBox;

        snippet.width = box.size.width;
        snippet.height = box.size.height;
      });
    } else {
      setState(() {
        snippet.width += dx;
        snippet.height += dy;

        snippet.width = snippet.width.clamp(50.0, double.infinity);
        snippet.height = snippet.height.clamp(50.0, double.infinity);
      });
    }
  }

  @override
  void initState() {
    super.initState();

    snippet = widget.snippet;
    preview = widget.preview;
    if (!preview) {
      onPanDown = widget.onPanDown;
      onPanEnd = widget.onPanEnd;
      editSnippetDialog = widget.editSnippetDialog;
      deleteSnippetDialog = widget.deleteSnippetDialog;
    }
  }

  @override
  void didUpdateWidget(covariant SnippetWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    snippet = widget.snippet;
  }

  Card uiCard() {
    final width = snippet.width == -1 ? null : snippet.width;
    late final double? height;
    late final double maxHeight;
    if (snippet.height == -1) {
      height = null;
      if (preview) {
        maxHeight = MediaQuery.of(context).size.height * 0.3;
      } else {
        maxHeight = double.infinity;
      }
    } else {
      height = snippet.height;
      maxHeight = double.infinity;
    }

    if (preview) {
      cursor = SystemMouseCursors.basic;
    } else {
      setState(() {
        if (grabbing) {
          cursor = SystemMouseCursors.grabbing;
        } else {
          cursor = SystemMouseCursors.grab;
        }
      });
    }
    return Card(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: MouseRegion(
          cursor: cursor,
          child: Container(
            key: _containerKey,
            padding: const EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: 16.0,
            ),
            width: width,
            height: height,
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // if (imageUrl != null) Image.network(imageUrl!),
                  if (snippet.imageUrl != null) Text(snippet.imageUrl!),
                  MarkdownBody(data: snippet.contentMarkdown),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (preview) {
      return uiCard();
    } else {
      final width = MediaQuery.of(context).size.width;
      final height = MediaQuery.of(context).size.height;

      // if (context.size != null) {
      //   snippet.xPosition = snippet.xPosition.clamp(0.0, width - context.size!.width);
      //   snippet.yPosition = snippet.yPosition.clamp(0.0, height - context.size!.height);
      // }

      return Positioned(
        left: snippet.xPosition,
        top: snippet.yPosition,
        child: GestureDetector(
          onTap: () => editSnippetDialog!(context, snippet),
          onDoubleTap: () => _resetSnippet(),
          onLongPress: () => deleteSnippetDialog!(context, snippet),
          onPanStart: (_) => setState(() {
            grabbing = true;
          }),
          onPanDown: (_) => onPanDown!(snippet),
          onPanUpdate: (details) {
            setState(() {
              snippet.xPosition += details.delta.dx;
              snippet.yPosition += details.delta.dy;
              snippet.xPosition = snippet.xPosition.clamp(
                0.0,
                width - context.size!.width,
              );
              snippet.yPosition = snippet.yPosition.clamp(
                0.0,
                height - context.size!.height,
              );
            });
          },
          onPanEnd: (_) {
            onPanEnd!();
            setState(() {
              grabbing = false;
            });
          },
          child: Stack(
            alignment: AlignmentGeometry.bottomEnd,
            children: [
              uiCard(),
              GestureDetector(
                onPanUpdate: (details) {
                  _onScale.call(details.delta.dx, details.delta.dy);
                },
                onPanEnd: (_) => onPanEnd!(),
                child: MouseRegion(
                  cursor: SystemMouseCursors.resizeUpLeftDownRight,
                  child: SizedBox(width: 16, height: 16),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
}
