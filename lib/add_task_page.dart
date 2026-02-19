import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:local_reader/grab_helper.dart';
import 'package:local_reader/grab_tasks.dart';
import 'package:local_reader/core/constants.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:provider/provider.dart';

class AddBookButton extends StatelessWidget {
  const AddBookButton({super.key});
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      elevation: 0,
      onPressed: () {
        showCupertinoModalBottomSheet(
          isDismissible: false,
          expand: true,
          context: context,
          builder: (context) {
            return Scaffold(
              body: PopScope(
                canPop: false,
                onPopInvoked: (didPop) async {
                  if (didPop) return;
                  
                  bool shouldClose = false;
                  await showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                            title: const Text('是否取消添加图书？'),
                            actions: <Widget>[
                              FilledButton.tonal(
                                child: const Text('是'),
                                onPressed: () {
                                  shouldClose = true;
                                  Navigator.of(context).pop();
                                },
                              ),
                              FilledButton(
                                child: const Text('否'),
                                onPressed: () {
                                  shouldClose = false;
                                  Navigator.of(context).pop();
                                },
                              ),
                            ],
                          ));
                  if (shouldClose && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, left: 16, right: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('添加图书',
                              style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold)),
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.help_outline_rounded),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const AddBookPage(),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
      child: const Icon(Icons.add),
    );
  }
}

class AddBookPage extends StatefulWidget {
  const AddBookPage({super.key});

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _AddBookPageState extends State<AddBookPage> {
  final TextEditingController _textEditingController = TextEditingController();

  Map<String, dynamic> bookInfo = {};
  bool isWorking = false;

  String selectedCover = '';

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final GrabTasksHelper grabTasksHelper =
        Provider.of<GrabTasksHelper>(context, listen: false);

    Widget askBookURL = Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextField(
          controller: _textEditingController,
          autofocus: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: '图书链接',
          ),
          keyboardType: TextInputType.url,
          enabled: !isWorking,
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
              icon: isWorking
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.6,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ))
                  : const Icon(Icons.add),
              onPressed: isWorking
                  ? null
                  : () async {
                      if (_textEditingController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('请输入图书链接'),
                                behavior: SnackBarBehavior.floating));
                        return;
                      }
                      setState(() => isWorking = true);
                      try {
                        bookInfo = await grabBookInfo(_textEditingController.text);
                        if (bookInfo['bookCover'] is List && (bookInfo['bookCover'] as List).isNotEmpty) {
                          selectedCover = (bookInfo['bookCover'] as List).last.toString();
                        } else if (bookInfo['bookCover'] is String) {
                          selectedCover = bookInfo['bookCover'] as String;
                        }
                        setState(() {
                          isWorking = false;
                        });
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text('获取图书信息失败: $e'),
                                  behavior: SnackBarBehavior.floating));
                        }
                        setState(() {
                          isWorking = false;
                        });
                      }
                    },
              label: const Text('获取')),
        ),
      ],
    );

    Widget bookInfoPage = Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              selectedCover,
              fit: BoxFit.cover,
              width: 100,
              height: 160,
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? stackTrace) {
                return const Icon(Icons.error_outline_rounded);
              },
            ),
            const SizedBox(width: 16),
            Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  bookInfo['bookName'] ?? '',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  bookInfo['bookAuthor'] ?? '',
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            )
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            FilledButton.tonalIcon(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  barrierDismissible: false, // user must tap button!
                  builder: (BuildContext context) {
                    return BookCoverDialog(
                      bookCovers: bookInfo['bookCover'],
                      onSelected: (String coverURL) {
                        setState(() {
                          selectedCover = coverURL;
                        });
                      },
                    );
                  },
                );
              },
              label: const Text('更改图书封面'),
              icon: const Icon(Icons.add_photo_alternate_rounded),
            ),
            const SizedBox(width: 16),
            FilledButton(
              onPressed: () {
                bookInfo['bookCover'] = selectedCover;
                grabTasksHelper.addCatalogueTaskAsync(bookInfo);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('任务已添加'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                Navigator.of(context).pop();
              },
              child: const Text('添加'),
            ),
          ],
        )
      ],
    );

    return AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeIn,
        child: bookInfo.isEmpty ? askBookURL : bookInfoPage,
        transitionBuilder: (child, animation) {
          return SlideTransitionX(
            direction: AxisDirection.right,
            position: animation,
            child: child,
          );
        });
  }
}

class BookCoverDialog extends StatefulWidget {
  final List<dynamic> bookCovers;
  final Function(String) onSelected;
  const BookCoverDialog(
      {super.key, required this.bookCovers, required this.onSelected});

  @override
  _BookCoverDialogState createState() => _BookCoverDialogState();
}

class _BookCoverDialogState extends State<BookCoverDialog> {
  String? selectedCover;
  @override
  void initState() {
    super.initState();
    if (widget.bookCovers.isNotEmpty) {
      selectedCover = widget.bookCovers.last.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('选取图书封面'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          child: GridView.builder(
            shrinkWrap: true,
            itemCount: widget.bookCovers.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 100,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 0.625,
              // mainAxisExtent:,
            ),
            itemBuilder: (BuildContext context, int index) {
              return GridTile(
                child: Stack(
                  alignment: Alignment.topLeft,
                  children: <Widget>[
                    Image.network(
                      widget.bookCovers[index].toString(),
                      fit: BoxFit.cover,
                      width: 100,
                      height: 160,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(10),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Radio<String>(
                          value: widget.bookCovers[index].toString(),
                          groupValue: selectedCover,
                          onChanged: (String? value) {
                            setState(() {
                              selectedCover = value;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: const Text('确定'),
          onPressed: () {
            widget.onSelected(selectedCover!);
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

class SlideTransitionX extends AnimatedWidget {
  SlideTransitionX({
    super.key,
    required Animation<double> position,
    this.transformHitTests = true,
    this.direction = AxisDirection.down,
    required this.child,
  }) : super(listenable: position) {
    switch (direction) {
      case AxisDirection.up:
        _tween = Tween(begin: const Offset(0, 1), end: const Offset(0, 0));
        break;
      case AxisDirection.right:
        _tween = Tween(begin: const Offset(-1, 0), end: const Offset(0, 0));
        break;
      case AxisDirection.down:
        _tween = Tween(begin: const Offset(0, -1), end: const Offset(0, 0));
        break;
      case AxisDirection.left:
        _tween = Tween(begin: const Offset(1, 0), end: const Offset(0, 0));
        break;
    }
  }

  final bool transformHitTests;

  final Widget child;

  final AxisDirection direction;

  late final Tween<Offset> _tween;

  @override
  Widget build(BuildContext context) {
    final position = listenable as Animation<double>;
    Offset offset = _tween.evaluate(position);
    if (position.status == AnimationStatus.reverse) {
      switch (direction) {
        case AxisDirection.up:
          offset = Offset(offset.dx, -offset.dy);
          break;
        case AxisDirection.right:
          offset = Offset(-offset.dx, offset.dy);
          break;
        case AxisDirection.down:
          offset = Offset(offset.dx, -offset.dy);
          break;
        case AxisDirection.left:
          offset = Offset(-offset.dx, offset.dy);
          break;
      }
    }
    return FractionalTranslation(
      translation: offset,
      transformHitTests: transformHitTests,
      child: child,
    );
  }
}

Future<Map<String, dynamic>> grabBookInfo(String url) async {
  final grabHelper = GrabHelper(
    desktopBrowserName: BrowserConfig.defaultEdge.browserName,
    desktopBrowserPath: BrowserConfig.defaultEdge.browserPath,
  );
  await grabHelper.initScript();
  return await compute((String url) async {
    await grabHelper.init();
    final bookInfo = await grabHelper.grabBookInfo(url);
    await grabHelper.dispose();
    return bookInfo;
  }, url);
}
