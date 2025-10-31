import 'package:apk2/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:apk2/services/admin_functions.dart';
import 'package:apk2/screens/admin/book_form_screen.dart';
import 'package:book_repository/book_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BooksAdminScreen extends StatefulWidget {
  const BooksAdminScreen({super.key});

  @override
  State<BooksAdminScreen> createState() => _BooksAdminScreenState();
}

class _BooksAdminScreenState extends State<BooksAdminScreen> {
  final _admin = AdminFunctionsService();
  final _booksRef = FirebaseFirestore.instance.collection('books');

  ThemeData _darkTheme(BuildContext context) {
    final base = ThemeData.dark();
    final scheme = base.colorScheme;
    return base.copyWith(
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withOpacity(0.08),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: scheme.outlineVariant.withOpacity(0.4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: scheme.outlineVariant.withOpacity(0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
              BorderSide(color: scheme.primary.withOpacity(0.8), width: 1.2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  Future<void> _openBookForm({Book? book}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => BookFormScreen(book: book),
      ),
    );

    if (result == true) {
      setState(() {});
    }
  }

  Future<void> _confirmDelete(String bookId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Book'),
        content: Text('Are you sure you want to delete "$bookId"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await _admin.deleteBook(bookId);
        if (mounted) setState(() {});
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Failed: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin =
        context.select((AuthenticationBloc b) => b.state.user?.isAdmin) == true;

    if (!isAdmin) {
      return MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.08)),
        child: Theme(
          data: _darkTheme(context),
          child: Scaffold(
            appBar: AppBar(title: const Text('Admin')),
            body: const Center(child: Text('Admins only')),
          ),
        ),
      );
    }

    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: const TextScaler.linear(1.08)),
      child: Theme(
        data: _darkTheme(context),
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Manage Books'),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: FilledButton.icon(
                  onPressed: () => _openBookForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Book'),
                ),
              )
            ],
          ),
          body: StreamBuilder<QuerySnapshot>(
            stream: _booksRef.orderBy('title').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return const Center(child: Text('No books'));
              }
              return LayoutBuilder(
                builder: (context, c) {
                  final width = c.maxWidth;
                  int crossAxisCount = 1;
                  if (width > 1400) {
                    crossAxisCount = 5;
                  } else if (width > 1100) {
                    crossAxisCount = 4;
                  } else if (width > 800) {
                    crossAxisCount = 3;
                  } else if (width > 500) {
                    crossAxisCount = 2;
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: docs.length,
                    itemBuilder: (ctx, i) {
                      final d = docs[i];
                      final b = Book.fromSnapshot(d);
                      return Card(
                        elevation: 2,
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => _openBookForm(book: b),
                                child: b.coverImageUrl.isNotEmpty
                                    ? Ink.image(
                                        image: NetworkImage(b.coverImageUrl),
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                      )
                                    : Container(
                                        width: double.infinity,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .surfaceContainerHighest
                                            .withOpacity(0.35),
                                        child: Center(
                                          child: Text(
                                            b.title.isNotEmpty
                                                ? b.title[0]
                                                : '?',
                                            style: const TextStyle(
                                                fontSize: 40,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    b.author.isNotEmpty
                                        ? b.author
                                        : 'Unknown author',
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      if (b.audioUrl != null &&
                                          b.audioUrl!.isNotEmpty)
                                        const Icon(Icons.audiotrack,
                                            size: 16, color: Colors.blue),
                                      if (b.audioUrl != null &&
                                          b.audioUrl!.isNotEmpty)
                                        const SizedBox(width: 4),
                                      if (b.podcastUrl != null &&
                                          b.podcastUrl!.isNotEmpty)
                                        const Icon(Icons.mic,
                                            size: 16, color: Colors.green),
                                      if (b.podcastUrl != null &&
                                          b.podcastUrl!.isNotEmpty)
                                        const SizedBox(width: 4),
                                      if (b.lectureUrl != null &&
                                          b.lectureUrl!.isNotEmpty)
                                        const Icon(Icons.school,
                                            size: 16, color: Colors.orange),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 20),
                                  tooltip: 'Edit',
                                  onPressed: () => _openBookForm(book: b),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red, size: 20),
                                  tooltip: 'Delete',
                                  onPressed: () => _confirmDelete(b.bookId),
                                ),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
