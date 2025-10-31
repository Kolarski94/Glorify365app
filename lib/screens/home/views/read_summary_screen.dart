import 'package:flutter/material.dart';
import 'package:book_repository/book_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart';
import 'package:apk2/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Added for Timestamp
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import './audio_player_screen.dart'; // Import the refactored audio player screen
import 'package:apk2/components/mode_switcher.dart'; // Import the new ModeSwitcher

import './chapter_selection_screen.dart';

// Define a callback type for mode changes
// typedef ModeChangeCallback = void Function(int mode); // Already defined in mode_switcher.dart if needed globally, or keep local if only here

class ReadSummaryScreen extends StatefulWidget {
  final Book book;
  final int? initialChapterIndex; // Added initialChapterIndex
  final int? initialImpressionIndex; // Added initialImpressionIndex

  const ReadSummaryScreen({
    super.key,
    required this.book,
    this.initialChapterIndex,
    this.initialImpressionIndex, // Added initialImpressionIndex
  });

  @override
  State<ReadSummaryScreen> createState() => _ReadSummaryScreenState();
}

class _ReadSummaryScreenState extends State<ReadSummaryScreen> {
  int _mode = 0; // 0 = read, 1 = listen
  double _fontSize = 18;
  bool _focused = false;
  bool _isDark = true;
  final GlobalKey<_FontSizeButtonState> _fontSizeKey = GlobalKey();
  PageController? _pageController;
  int _currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentPageIndex = widget.initialChapterIndex ?? 0;
    _pageController = PageController(initialPage: _currentPageIndex);
  }

  @override
  void didUpdateWidget(ReadSummaryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialChapterIndex != null &&
        _pageController?.hasClients == true &&
        _pageController!.page?.round() != widget.initialChapterIndex!) {
      // Animate only if in read mode. If in listen mode, page changes are not relevant here.
      if (_mode == 0) {
        _pageController!.animateToPage(
          widget.initialChapterIndex!,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  void _toggleFocus() {
    // Only allow focus toggle in read mode
    if (_mode == 0) {
      setState(() => _focused = !_focused);
    }
  }

  void _closeFontSlider() {
    _fontSizeKey.currentState?.hideSlider();
  }

  void _toggleTheme() => setState(() => _isDark = !_isDark);

  String? _getActualChapterTitle(Book book, int index) {
    if (book.chapterTitles != null &&
        index >= 0 &&
        index < book.chapterTitles!.length &&
        book.chapterTitles![index].isNotEmpty) {
      return book.chapterTitles![index];
    }
    return null;
  }

  void _toggleImpressionBookmark(
    BookmarkedImpressionEntity impressionToToggle,
    bool isCurrentlyBookmarked,
    MyUser currentUser,
  ) {
    List<BookmarkedImpressionEntity> updatedBookmarks =
        List.from(currentUser.bookmarkedImpressions);

    if (isCurrentlyBookmarked) {
      updatedBookmarks.removeWhere((bm) =>
          bm.bookId == impressionToToggle.bookId &&
          bm.chapterIndex == impressionToToggle.chapterIndex &&
          bm.impressionIndexInChapter ==
              impressionToToggle.impressionIndexInChapter);
    } else {
      updatedBookmarks.add(impressionToToggle);
    }

    MyUser updatedUser =
        currentUser.copyWith(bookmarkedImpressions: updatedBookmarks);

    // IMPORTANT: Verify that UpdateUserData is the correct event name in your AuthenticationBloc
    context.read<AuthenticationBloc>().add(UpdateUserData(updatedUser));
  }

  void _changeMode(int newMode) {
    if (_mode == newMode) {
      return; // Avoid unnecessary rebuilds if mode is already set
    }

    setState(() {
      _mode = newMode;
      // When switching modes, ensure focus is reset if coming from read mode to listen mode
      if (newMode == 1 && _focused) {
        _focused = false;
      }
      // If switching from listen mode back to read mode, and a specific chapter was targeted
      // ensure the PageController is updated if necessary.
      // However, initialChapterIndex is primarily for initial load or external navigation.
      // For now, simply changing _mode should be sufficient for AnimatedSwitcher.
    });
    _closeFontSlider(); // Close font slider when changing mode
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _isDark ? Colors.black : Colors.white;
    final textColor = _isDark ? Colors.white : Colors.black;

    return BlocBuilder<AuthenticationBloc, AuthenticationState>(
      builder: (context, authState) {
        final MyUser currentUser = authState.user ?? MyUser.empty;

        return Scaffold(
          backgroundColor: _mode == 0
              ? bgColor
              : Colors.transparent, // Audio player handles its own bg
          extendBodyBehindAppBar:
              _mode == 1, // Extend body if in listen mode for blurred bg effect
          appBar: _mode == 1
              ? AppBar(
                  // AppBar for Listen Mode
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white),
                    tooltip: 'Back to Read Mode',
                    onPressed: () => _changeMode(0),
                  ),
                  // Optionally, add a title or actions specific to listen mode
                )
              : (_focused // AppBar for Read Mode (or null if focused)
                  ? null
                  : AppBar(
                      backgroundColor: bgColor,
                      elevation: 0,
                      titleSpacing: 0,
                      title: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                if (widget.book.summary.isNotEmpty) {
                                  _closeFontSlider();
                                  final selectedChapter =
                                      await Navigator.push<int>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          ChapterSelectionScreen(
                                        book: widget.book,
                                        currentChapterIndex: _currentPageIndex,
                                        onChapterSelected: (index) {
                                          // ChapterSelectionScreen pops itself
                                        },
                                        textColor: textColor,
                                        backgroundColor: bgColor,
                                        isDarkTheme: _isDark,
                                      ),
                                    ),
                                  );
                                  if (selectedChapter != null &&
                                      mounted &&
                                      _pageController?.hasClients == true) {
                                    _pageController!
                                        .jumpToPage(selectedChapter);
                                  }
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(left: 16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      widget.book.title,
                                      style: TextStyle(
                                          color: textColor,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ), // End of title Row
                      iconTheme:
                          IconThemeData(color: textColor), // Existing iconTheme
                      actions: <Widget>[
                        // Font size button only in read mode
                        _FontSizeButton(
                          key: _fontSizeKey,
                          fontSize: _fontSize,
                          onChanged: (newSize) =>
                              setState(() => _fontSize = newSize),
                          textColor: textColor,
                        ),
                        IconButton(
                          icon: Icon(
                              _isDark ? Icons.light_mode : Icons.dark_mode,
                              color: textColor),
                          tooltip: _isDark ? 'Light mode' : 'Dark mode',
                          onPressed: _toggleTheme,
                        ),
                        IconButton(
                          icon: Icon(Icons.toc,
                              color: textColor), // Table of Contents icon
                          tooltip: 'Select Chapter',
                          onPressed: () {
                            _closeFontSlider();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChapterSelectionScreen(
                                  book: widget.book,
                                  currentChapterIndex: _currentPageIndex,
                                  onChapterSelected:
                                      (int selectedChapterIndex) {
                                    if (_pageController?.hasClients == true &&
                                        _pageController!.page?.round() !=
                                            selectedChapterIndex) {
                                      _pageController!.animateToPage(
                                        selectedChapterIndex,
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      );
                                    }
                                  },
                                  textColor: textColor,
                                  backgroundColor: bgColor,
                                  isDarkTheme: _isDark,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    )),
          body: Column(
            // Use Column to stack AnimatedSwitcher and ModeSwitcher
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: _mode == 0
                      ? GestureDetector(
                          key: const ValueKey(
                              'reader_content'), // Key for AnimatedSwitcher
                          onTap: _toggleFocus,
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: widget.book.summary.length,
                            onPageChanged: (index) {
                              setState(() {
                                _currentPageIndex = index;
                              });
                              _closeFontSlider();
                            },
                            itemBuilder: (context, pageIndex) {
                              int? impressionToScrollTo;
                              if (pageIndex == widget.initialChapterIndex &&
                                  widget.initialImpressionIndex != null) {
                                impressionToScrollTo =
                                    widget.initialImpressionIndex;
                              }
                              // Removed redundant else-if block, covered by initial check or subsequent updates

                              return _EpubLikeReader(
                                key: ValueKey(
                                    'chapter_${widget.book.bookId}_$pageIndex'),
                                bookId: widget.book.bookId,
                                chapterIndex: pageIndex,
                                chapterTitle: _getActualChapterTitle(
                                    widget.book, pageIndex),
                                chapterContent: widget.book.summary[pageIndex],
                                fontSize: _fontSize,
                                textColor: textColor,
                                bgColor: bgColor,
                                allBookmarkedImpressions:
                                    currentUser.bookmarkedImpressions,
                                onToggleImpressionBookmark: (impressionToToggle,
                                    isCurrentlyBookmarked) {
                                  _toggleImpressionBookmark(impressionToToggle,
                                      isCurrentlyBookmarked, currentUser);
                                },
                                initialScrollIndex: impressionToScrollTo,
                              );
                            },
                          ),
                        )
                      : AudioPlayerScreen(
                          // Key for AnimatedSwitcher
                          key: const ValueKey('audio_player_content'),
                          book: widget.book,
                          // onModeChange is not needed here as AppBar handles it
                        ),
                ),
              ),
              // Persistent ModeSwitcher at the bottom
              Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom +
                      16, // Adjust padding as needed
                  top: 8, // Add some top padding
                ),
                child: ModeSwitcher(
                  currentMode: _mode,
                  onModeSelected: _changeMode,
                  listenEnabled: (widget.book.audioUrl != null &&
                      widget.book.audioUrl!.isNotEmpty),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FontSizeButton extends StatefulWidget {
  final double fontSize;
  final ValueChanged<double> onChanged;
  final Color textColor;
  const _FontSizeButton(
      {required this.fontSize,
      required this.onChanged,
      required this.textColor,
      super.key});

  @override
  State<_FontSizeButton> createState() => _FontSizeButtonState();
}

class _FontSizeButtonState extends State<_FontSizeButton>
    with SingleTickerProviderStateMixin {
  bool _showSlider = false;
  OverlayEntry? _overlayEntry;
  bool _parentIsDark = true; // Default, will be updated

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Access _isDark from the parent state (_ReadSummaryScreenState)
    final parentState =
        context.findAncestorStateOfType<_ReadSummaryScreenState>();
    if (parentState != null) {
      _parentIsDark = parentState._isDark;
    }
  }

  void _toggleSlider() {
    if (_showSlider) {
      hideSlider();
    } else {
      // Update _parentIsDark before showing slider, in case theme changed
      final parentState =
          context.findAncestorStateOfType<_ReadSummaryScreenState>();
      if (parentState != null) {
        _parentIsDark = parentState._isDark;
      }
      showSlider();
    }
  }

  void showSlider() {
    _showSlider = true;
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() {});
  }

  void hideSlider() {
    if (_showSlider) {
      _showSlider = false;
      _overlayEntry?.remove();
      _overlayEntry = null;
      if (mounted) setState(() {});
    }
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var offset = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(
      builder: (context) => Positioned(
        left: 0,
        right: 0,
        top: offset.dy + renderBox.size.height + 8,
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: () {
              if (mounted) hideSlider();
            },
            behavior: HitTestBehavior.translucent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _parentIsDark ? Colors.grey[850] : Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(_parentIsDark ? 0.3 : 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.format_size,
                      color: widget.textColor.withOpacity(0.7)),
                  Expanded(
                    child: Slider(
                      value: widget.fontSize,
                      min: 12,
                      max: 32,
                      divisions: 20,
                      label: widget.fontSize.round().toString(),
                      onChanged: widget.onChanged,
                      activeColor: Colors.deepPurpleAccent,
                      inactiveColor: widget.textColor.withOpacity(0.3),
                    ),
                  ),
                  Text(
                    '${widget.fontSize.round()}pt',
                    style: TextStyle(color: widget.textColor, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.text_fields, color: widget.textColor),
      tooltip: 'Text settings',
      onPressed: _toggleSlider,
    );
  }
}

class _EpubLikeReader extends StatefulWidget {
  final String bookId;
  final int chapterIndex;
  final String? chapterTitle;
  final String chapterContent;
  final double fontSize;
  final Color textColor;
  final Color bgColor;
  final List<BookmarkedImpressionEntity> allBookmarkedImpressions;
  final Function(BookmarkedImpressionEntity, bool) onToggleImpressionBookmark;
  final int? initialScrollIndex; // ADDED

  const _EpubLikeReader({
    super.key,
    required this.bookId,
    required this.chapterIndex,
    this.chapterTitle,
    required this.chapterContent,
    required this.fontSize,
    required this.textColor,
    required this.bgColor,
    required this.allBookmarkedImpressions,
    required this.onToggleImpressionBookmark,
    this.initialScrollIndex, // ADDED
  });

  @override
  State<_EpubLikeReader> createState() => _EpubLikeReaderState();
}

class _EpubLikeReaderState extends State<_EpubLikeReader> {
  late ItemScrollController
      _itemScrollController; // ADDED: Manages its own controller
  late ItemPositionsListener _itemPositionsListener;

  @override
  void initState() {
    super.initState();
    _itemScrollController =
        ItemScrollController(); // ADDED: Initialize local controller
    _itemPositionsListener = ItemPositionsListener.create();

    // ADDED: Scroll to initial index if provided for this chapter instance
    if (widget.initialScrollIndex != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _itemScrollController.isAttached) {
          _itemScrollController.scrollTo(
            index: widget.initialScrollIndex!,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOutCubic,
            alignment: 0.1, // Adjust alignment as needed (0.0 to 1.0)
          );
        }
      });
    }
  }

  // ADDED: didUpdateWidget to handle changes to initialScrollIndex
  @override
  void didUpdateWidget(_EpubLikeReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialScrollIndex != null &&
        widget.initialScrollIndex != oldWidget.initialScrollIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _itemScrollController.isAttached) {
          _itemScrollController.scrollTo(
            index: widget.initialScrollIndex!,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOutCubic,
            alignment: 0.1,
          );
        }
      });
    }
  }

  // _buildContentWidgets moved inside _EpubLikeReaderState
  List<Widget> _buildContentWidgets(String content, TextStyle defaultStyle,
      Color iconColor, bool isDarkTheme) {
    List<Widget> widgets = [];
    String startMarker = '!!!?';
    String endMarker = '?!!!';
    int currentIndex = 0;
    int impressionIndexInChapter = 0;

    while (currentIndex < content.length) {
      int startIndex = content.indexOf(startMarker, currentIndex);

      if (startIndex == -1) {
        if (currentIndex < content.length) {
          widgets.add(Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: SelectableText(
              content.substring(currentIndex),
              style: defaultStyle,
              textAlign: TextAlign.justify,
            ),
          ));
        }
        break;
      }

      if (startIndex > currentIndex) {
        widgets.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: SelectableText(
            content.substring(currentIndex, startIndex),
            style: defaultStyle,
            textAlign: TextAlign.justify,
          ),
        ));
      }

      int endIndexMarker =
          content.indexOf(endMarker, startIndex + startMarker.length);

      if (endIndexMarker == -1) {
        widgets.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: SelectableText(
            content.substring(startIndex), // Use startIndex here
            style: defaultStyle,
            textAlign: TextAlign.justify,
          ),
        ));
        break;
      }

      String impressionText =
          content.substring(startIndex + startMarker.length, endIndexMarker);

      String impressionTextPreview = impressionText.length > 70
          ? '${impressionText.substring(0, 70)}...'
          : impressionText;

      widgets.add(_ImpressionDisplayWidget(
        key: ValueKey(
            'impression_${widget.bookId}_${widget.chapterIndex}_$impressionIndexInChapter'),
        text: impressionText,
        textStyle: defaultStyle,
        iconColor: iconColor,
        isDarkTheme: isDarkTheme,
        bookId: widget.bookId,
        chapterIndex: widget.chapterIndex,
        impressionIndexInChapter: impressionIndexInChapter,
        impressionTextPreview: impressionTextPreview,
        allBookmarkedImpressions: widget.allBookmarkedImpressions,
        onToggleBookmark: widget.onToggleImpressionBookmark,
      ));
      currentIndex = endIndexMarker + endMarker.length;
      impressionIndexInChapter++;
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    final defaultTextStyle = TextStyle(
      color: widget.textColor,
      fontSize: widget.fontSize,
      height: 1.7,
      fontFamily: 'Georgia',
      letterSpacing: 0.1,
    );

    final bool isDarkThemeForImpressions = widget.bgColor == Colors.black;
    final List<Widget> contentWidgets = [];

    // Add chapter title as first item, bold, larger, same font
    if (widget.chapterTitle != null && widget.chapterTitle!.isNotEmpty) {
      contentWidgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Text(
            widget.chapterTitle!,
            style: defaultTextStyle.copyWith(
              fontSize: defaultTextStyle.fontSize! * 1.35,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.left,
          ),
        ),
      );
    }

    contentWidgets.addAll(_buildContentWidgets(widget.chapterContent,
        defaultTextStyle, widget.textColor, isDarkThemeForImpressions));

    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 8), // Added padding
      child: ScrollablePositionedList.builder(
        itemCount: contentWidgets.length, // Use the length of contentWidgets
        itemBuilder: (context, index) {
          return contentWidgets[index]; // Return the widget directly
        },
        itemScrollController:
            _itemScrollController, // CHANGED: Use local controller
        itemPositionsListener: _itemPositionsListener,
      ),
    );
  }
}

class _ImpressionDisplayWidget extends StatelessWidget {
  final String text;
  final TextStyle textStyle;
  final Color iconColor;
  final bool isDarkTheme;
  final String bookId;
  final int chapterIndex;
  final int impressionIndexInChapter;
  final String impressionTextPreview;
  final List<BookmarkedImpressionEntity> allBookmarkedImpressions;
  final Function(BookmarkedImpressionEntity, bool) onToggleBookmark;

  const _ImpressionDisplayWidget({
    super.key,
    required this.text, // Ensure 'text' parameter is present
    required this.textStyle,
    required this.iconColor,
    required this.isDarkTheme,
    required this.bookId,
    required this.chapterIndex,
    required this.impressionIndexInChapter,
    required this.impressionTextPreview,
    required this.allBookmarkedImpressions,
    required this.onToggleBookmark,
  });

  @override
  Widget build(BuildContext context) {
    final Color borderColor = isDarkTheme
        ? (Colors.blueGrey[700] ?? Colors.blueGrey.shade700)
        : (Colors.blueGrey[200] ?? Colors.blueGrey.shade200);

    final double iconSize = (textStyle.fontSize ?? 16) * 1.15;

    final bool isCurrentlyBookmarked = allBookmarkedImpressions.any((bm) =>
        bm.bookId == bookId &&
        bm.chapterIndex == chapterIndex &&
        bm.impressionIndexInChapter == impressionIndexInChapter);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      padding: const EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 8.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2.0),
                child: Icon(
                  Icons.lightbulb_outline_rounded,
                  color: iconColor,
                  size: iconSize,
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: SelectableText(
                  text,
                  style: textStyle.copyWith(
                    fontStyle: FontStyle.italic,
                    color: textStyle.color?.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.justify,
                ),
              ),
            ],
          ),
          Divider(
            color: borderColor.withOpacity(0.7),
            thickness: 0.8,
            height: 24,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(
                  isCurrentlyBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isCurrentlyBookmarked
                      ? Colors.deepPurpleAccent
                      : iconColor.withOpacity(0.7),
                ),
                tooltip: isCurrentlyBookmarked
                    ? 'Remove Bookmark'
                    : 'Bookmark Impression',
                onPressed: () {
                  final impressionEntity = BookmarkedImpressionEntity(
                    bookId: bookId,
                    chapterIndex: chapterIndex,
                    impressionIndexInChapter: impressionIndexInChapter,
                    impressionTextPreview: impressionTextPreview,
                    timestamp: Timestamp.now(),
                  );
                  onToggleBookmark(impressionEntity, isCurrentlyBookmarked);
                },
              ),
              IconButton(
                icon: Icon(Icons.share_outlined,
                    color: iconColor.withOpacity(0.7)),
                tooltip: 'Share Impression',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Share action (not implemented yet)')),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AudioPlayerWidget extends StatelessWidget {
  const _AudioPlayerWidget();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[900] : Colors.grey[200],
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.headphones_rounded,
                color: Colors.deepPurpleAccent, size: 48),
            const SizedBox(height: 18),
            Text(
              'Audio Player Mode',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white70 : Colors.black87),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Listening to audio summary is not yet available for this book.',
              style: TextStyle(
                  fontSize: 15,
                  color: (isDark ? Colors.white60 : Colors.black54)
                      .withOpacity(0.7)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color textColor;
  const _ModeButton(
      {required this.icon,
      required this.label,
      required this.selected,
      required this.onTap,
      required this.textColor});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? Colors.deepPurpleAccent.withOpacity(0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: selected ? Colors.deepPurpleAccent : textColor,
                size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  color: selected ? Colors.deepPurpleAccent : textColor,
                  fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
