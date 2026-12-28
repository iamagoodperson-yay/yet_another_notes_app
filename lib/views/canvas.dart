import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:file_picker/file_picker.dart';

import 'package:yet_another_notes_app/main.dart';

class Snippet {
  final String id = UniqueKey().toString();
  String? contentMarkdown;
  Uint8List? image;

  double xPosition;
  double yPosition;

  double width;
  double height;

  Snippet({
    this.contentMarkdown,
    this.image,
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
  bool isTextSnippet = true;
  Uint8List? pickedImageBytes;

  late final Canvas canvas;
  List<Snippet> snippets = [];

  void _addSnippet(String? contentMarkdown, Uint8List? imageBytes) {
    setState(() {
      if (isTextSnippet) {
        final xPos = MediaQuery.of(context).size.width * 0.5;
        snippets.add(
          Snippet(
            contentMarkdown: contentMarkdown,
            xPosition: xPos,
            yPosition: 50,
            width: -1,
            height: -1,
          ),
        );
      } else {
        final size = MediaQuery.of(context).size * 0.5;
        snippets.add(
          Snippet(
            image: imageBytes,
            xPosition: 50,
            yPosition: 50,
            width: size.width,
            height: size.height,
          ),
        );
      }
    });

    _save();
  }

  void _editSnippet(String id, String? contentMarkdown, Uint8List? imageBytes) {
    final snippet = snippets.firstWhere((snippet) => snippet.id == id);
    setState(() {
      snippet.contentMarkdown = contentMarkdown;
      snippet.image = contentMarkdown == null ? imageBytes : null;
      if (!isTextSnippet) {
        final size = MediaQuery.of(context).size * 0.5;
        snippet.width = snippet.width.clamp(50.0, size.width);
        snippet.height = snippet.height.clamp(50.0, size.height);
      }
    });

    _save();
  }

  void _deleteSnippet(String id) => setState(() {
    snippets.removeWhere((snippet) => snippet.id == id);

    _save();
  });

  void reset() {
    _contentController.clear();
    pickedImageBytes = null;
    isTextSnippet = true;
  }

  void onPanDown(Snippet snippet) => setState(() {
    snippets.removeWhere((s) => s.id == snippet.id);
    snippets.add(snippet);
  });

  Column snippetForm(StateSetter setDialogState) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text('Snippet type: ${isTextSnippet ? 'Text' : 'Image'}'),
          Switch(
            value: isTextSnippet,
            onChanged: (value) => setDialogState(() {
              isTextSnippet = value;
            }),
          ),
        ],
      ),
      if (isTextSnippet)
        TextField(
          controller: _contentController,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'Text',
          ),
          autofocus: true,
          keyboardType: TextInputType.multiline,
          minLines: 3,
          maxLines: 10,
          onChanged: (value) => setDialogState(() {}),
        ),
      if (isTextSnippet && _contentController.text.isNotEmpty)
        Center(
          child: SnippetWidget(
            snippet: Snippet(
              contentMarkdown: _contentController.text,
              xPosition: 0,
              yPosition: 0,
              width: -1,
              height: -1,
            ),
            preview: true,
          ),
        ),
      if (!isTextSnippet)
        ElevatedButton(
          onPressed: () async {
            final result = await FilePicker.pickFile(type: FileType.image);
            if (result != null) {
              final imageBytes = await result.readAsBytes();
              setDialogState(() {
                pickedImageBytes = imageBytes;
              });
            }
          },
          child: const Text('Upload Image'),
        ),
      if (!isTextSnippet && pickedImageBytes != null)
        Center(
          child: Image.memory(
            pickedImageBytes!,
            height: MediaQuery.of(context).size.height * 0.4,
          ),
        ),
    ],
  );

  void addSnippetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) => AlertDialog(
          title: const Text('Add Snippet'),
          content: snippetForm(setDialogState),
          actions: [
            SimpleDialogOption(
              onPressed: () {
                if (isTextSnippet) {
                  if (_contentController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter some text')),
                    );
                  } else {
                    _addSnippet(_contentController.text, null);
                    reset();
                    Navigator.pop(context);
                  }
                } else {
                  if (pickedImageBytes == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please upload an image')),
                    );
                  } else {
                    _addSnippet(null, pickedImageBytes);
                    reset();
                    Navigator.pop(context);
                  }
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
    if (snippet.contentMarkdown != null) {
      _contentController.text = snippet.contentMarkdown!;
      isTextSnippet = true;
    } else {
      pickedImageBytes = snippet.image;
      isTextSnippet = false;
    }
    showDialog(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) => AlertDialog(
          title: const Text('Edit Snippet'),
          content: snippetForm(setDialogState),
          actions: [
            SimpleDialogOption(
              onPressed: () {
                if (isTextSnippet) {
                  if (_contentController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter some text')),
                    );
                  } else {
                    _editSnippet(snippet.id, _contentController.text, null);
                    reset();
                    Navigator.pop(context);
                  }
                } else {
                  if (pickedImageBytes == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please upload an image')),
                    );
                  } else {
                    _editSnippet(snippet.id, null, pickedImageBytes);
                    reset();
                    Navigator.pop(context);
                  }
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
            const Text('Are you sure you want to delete this snippet?'),
            SnippetWidget(snippet: snippet, preview: true),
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
        final encodedImage = snippetMap['image'] as String?;
        final imageBytes =
            encodedImage == null ? null : base64Decode(encodedImage);

        return Snippet(
          contentMarkdown: snippetMap['contentMarkdown'],
          image: imageBytes,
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

    final snippetStrings = await Future.wait(
      snippets.map((snippet) async {
        return jsonEncode({
          'contentMarkdown': snippet.contentMarkdown,
          'image': snippet.image == null ? null : base64Encode(snippet.image!),
          'xPosition': snippet.xPosition,
          'yPosition': snippet.yPosition,
          'width': snippet.width,
          'height': snippet.height,
        });
      }),
    );

    await prefs.setStringList(canvas.id, snippetStrings);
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
                preview: false,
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
              onPressed: () => Navigator.pop(context),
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
      if (snippet.contentMarkdown != null) {
        snippet.width = -1;
        snippet.height = -1;
      } else {
        final size = MediaQuery.of(context).size * 0.5;
        snippet.width = size.width;
        snippet.height = size.height;
      }
    });
  }

  void _onScale(double dx, double dy) {
    if (preview) return;
    setState(() {
      if (snippet.width == -1 || snippet.height == -1) {
        final RenderBox box = _containerKey.currentContext!.findRenderObject() as RenderBox;

        snippet.width = box.size.width;
        snippet.height = box.size.height;
      } else {
        snippet.width += dx;
        snippet.height += dy;

        final size = MediaQuery.of(context).size;
        snippet.width = snippet.width.clamp(50.0, size.width);
        snippet.height = snippet.height.clamp(50.0, size.height);
      }
    });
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
                children: [
                  // if (imageUrl != null) Image.network(imageUrl!),
                  if (snippet.image != null) Image.memory(snippet.image!),
                  if (snippet.contentMarkdown != null) MarkdownBody(data: snippet.contentMarkdown!),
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
