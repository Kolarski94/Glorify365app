import 'package:flutter/material.dart';
import 'package:book_repository/book_repository.dart';

class ChapterSelectionScreen extends StatelessWidget {
  final Book book;
  final int currentChapterIndex;
  final Function(int) onChapterSelected;
  final Color textColor;
  final Color backgroundColor;
  final bool isDarkTheme;

  const ChapterSelectionScreen({
    super.key,
    required this.book,
    required this.currentChapterIndex,
    required this.onChapterSelected,
    required this.textColor,
    required this.backgroundColor,
    required this.isDarkTheme,
  });

  String? _getChapterTitle(int index) {
    if (book.chapterTitles != null &&
        index >= 0 &&
        index < book.chapterTitles!.length &&
        book.chapterTitles![index].isNotEmpty) {
      return book.chapterTitles![index];
    }
    return null;
  }

  // Helper to extract all impressions from all chapters
  List<_ImpressionData> _extractImpressions(Book book) {
    final List<_ImpressionData> impressions = [];
    const startMarker = '!!!?';
    const endMarker = '?!!!';
    for (int chapterIdx = 0; chapterIdx < book.summary.length; chapterIdx++) {
      final content = book.summary[chapterIdx];
      int currentIndex = 0;
      while (currentIndex < content.length) {
        int startIndex = content.indexOf(startMarker, currentIndex);
        if (startIndex == -1) break;
        int endIndex =
            content.indexOf(endMarker, startIndex + startMarker.length);
        if (endIndex == -1) break;
        final impressionText =
            content.substring(startIndex + startMarker.length, endIndex).trim();
        if (impressionText.isNotEmpty) {
          impressions.add(_ImpressionData(
            chapterIndex: chapterIdx,
            impression: impressionText,
          ));
        }
        currentIndex = endIndex + endMarker.length;
      }
    }
    return impressions;
  }

  @override
  Widget build(BuildContext context) {
    final Color selectedColor = isDarkTheme
        ? Colors.tealAccent[200]!
        : Theme.of(context).colorScheme.primary;
    final Color unselectedTextColor = textColor;
    final Color subtleBorderColor = textColor.withOpacity(0.12);
    final impressions = _extractImpressions(book);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          title: Text('Contents', style: TextStyle(color: textColor)),
          backgroundColor: backgroundColor,
          elevation: 0,
          iconTheme: IconThemeData(color: textColor),
          bottom: TabBar(
            labelColor: selectedColor,
            unselectedLabelColor: textColor.withOpacity(0.7),
            indicatorColor: selectedColor,
            labelStyle:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            unselectedLabelStyle:
                const TextStyle(fontSize: 17, fontWeight: FontWeight.normal),
            tabs: const [
              Tab(text: 'Chapters'),
              Tab(text: 'Impressions'),
            ],
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDarkTheme ? 0.3 : 0.1),
                blurRadius: 10,
                spreadRadius: 1,
              )
            ],
          ),
          child: TabBarView(
            children: [
              // Chapters tab
              Column(
                children: [
                  // Uklonjen dupli naslov
                  Divider(color: subtleBorderColor, height: 1, thickness: 1),
                  Expanded(
                    child: ListView.builder(
                      controller: ScrollController(),
                      itemCount: book.summary.length,
                      itemBuilder: (context, index) {
                        final title = _getChapterTitle(index);
                        final displayTitle = title != null
                            ? "Chapter ${index + 1}: $title"
                            : "Chapter ${index + 1}";
                        final bool isSelected = index == currentChapterIndex;

                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              onChapterSelected(index);
                              Navigator.pop(context);
                            },
                            splashColor: selectedColor.withOpacity(0.1),
                            highlightColor: selectedColor.withOpacity(0.05),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 18),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                      color: subtleBorderColor, width: 0.8),
                                ),
                              ),
                              child: Row(
                                children: [
                                  if (isSelected)
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(right: 10.0),
                                      child: Icon(Icons.label_important_rounded,
                                          color: selectedColor, size: 22),
                                    )
                                  else
                                    const Padding(
                                      padding: EdgeInsets.only(right: 10.0),
                                      child: Icon(Icons.label_important_rounded,
                                          color: Colors.transparent, size: 22),
                                    ),
                                  Expanded(
                                    child: Text(
                                      displayTitle,
                                      style: TextStyle(
                                        color: isSelected
                                            ? selectedColor
                                            : unselectedTextColor,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                        fontSize: 16.5,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    "${index + 1}",
                                    style: TextStyle(
                                      color: isSelected
                                          ? selectedColor.withOpacity(0.9)
                                          : unselectedTextColor
                                              .withOpacity(0.6),
                                      fontSize: 14,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              // Impressions tab
              Column(
                children: [
                  // Uklonjen dupli naslov
                  Divider(color: subtleBorderColor, height: 1, thickness: 1),
                  Expanded(
                    child: impressions.isEmpty
                        ? Center(
                            child: Text(
                              'No impressions found.',
                              style:
                                  TextStyle(color: textColor.withOpacity(0.7)),
                            ),
                          )
                        : ListView.separated(
                            controller: ScrollController(),
                            itemCount: impressions.length,
                            separatorBuilder: (context, idx) => Divider(
                              color: subtleBorderColor,
                              height: 1,
                              thickness: 0.7,
                            ),
                            itemBuilder: (context, idx) {
                              final imp = impressions[idx];
                              final chapterTitle =
                                  _getChapterTitle(imp.chapterIndex);
                              final displayChapter = chapterTitle != null
                                  ? "Chapter ${imp.chapterIndex + 1}: $chapterTitle"
                                  : "Chapter ${imp.chapterIndex + 1}";
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 10),
                                title: Text(
                                  imp.impression,
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 15.5,
                                  ),
                                ),
                                subtitle: Text(
                                  displayChapter,
                                  style: TextStyle(
                                    color: textColor.withOpacity(0.6),
                                    fontSize: 13.5,
                                  ),
                                ),
                                onTap: () {
                                  onChapterSelected(imp.chapterIndex);
                                  Navigator.pop(context);
                                },
                                leading: Icon(Icons.lightbulb_outline,
                                    color: selectedColor, size: 22),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Helper class for impression data
class _ImpressionData {
  final int chapterIndex;
  final String impression;
  _ImpressionData({required this.chapterIndex, required this.impression});
}
