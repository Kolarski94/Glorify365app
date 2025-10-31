import 'package:apk2/services/admin_functions.dart';
import 'package:book_repository/book_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

class BookFormScreen extends StatefulWidget {
  final Book? book;

  const BookFormScreen({super.key, this.book});

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _admin = AdminFunctionsService();
  final _booksRef = FirebaseFirestore.instance.collection('books');
  final _formKey = GlobalKey<FormState>();

  // Simple URL validation
  final _urlRegex = RegExp(r'^(https?:)\/\/');

  // Controllers
  late final TextEditingController titleCtrl;
  late final TextEditingController authorCtrl;
  late final TextEditingController coverCtrl;
  late final TextEditingController descCtrl;
  late final TextEditingController genresCtrl;
  late final TextEditingController summaryCtrl;
  late final TextEditingController audioUrlCtrl;
  late final TextEditingController chapterCountCtrl;
  late final TextEditingController ertCtrl;
  late final TextEditingController aboutAuthorCtrl;
  late final TextEditingController chapterTitlesCtrl;
  late final TextEditingController podcastUrlCtrl;
  late final TextEditingController lectureUrlCtrl;
  late final TextEditingController amazonUrlCtrl;

  @override
  void initState() {
    super.initState();

    // Initialize controllers with existing book data if editing
    titleCtrl = TextEditingController(text: widget.book?.title ?? '');
    authorCtrl = TextEditingController(text: widget.book?.author ?? '');
    coverCtrl = TextEditingController(text: widget.book?.coverImageUrl ?? '');
    descCtrl = TextEditingController(text: widget.book?.description ?? '');
    genresCtrl =
        TextEditingController(text: (widget.book?.genres ?? []).join(', '));
    summaryCtrl = TextEditingController(
        text: (widget.book?.summary ?? []).join('\n\n\n'));
    audioUrlCtrl = TextEditingController(text: widget.book?.audioUrl ?? '');
    chapterCountCtrl = TextEditingController(
        text: (widget.book?.chapterCount ?? '').toString());
    ertCtrl = TextEditingController(
        text: (widget.book?.estimatedReadingTime ?? '').toString());
    aboutAuthorCtrl =
        TextEditingController(text: widget.book?.aboutAuthor ?? '');
    chapterTitlesCtrl = TextEditingController(
        text: (widget.book?.chapterTitles ?? []).join('\n'));
    podcastUrlCtrl = TextEditingController(text: widget.book?.podcastUrl ?? '');
    lectureUrlCtrl = TextEditingController(text: widget.book?.lectureUrl ?? '');
    amazonUrlCtrl = TextEditingController(text: widget.book?.amazonUrl ?? '');
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    authorCtrl.dispose();
    coverCtrl.dispose();
    descCtrl.dispose();
    genresCtrl.dispose();
    summaryCtrl.dispose();
    audioUrlCtrl.dispose();
    chapterCountCtrl.dispose();
    ertCtrl.dispose();
    aboutAuthorCtrl.dispose();
    chapterTitlesCtrl.dispose();
    podcastUrlCtrl.dispose();
    lectureUrlCtrl.dispose();
    amazonUrlCtrl.dispose();
    super.dispose();
  }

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

  // Funkcija za odabir i upload slike
  Future<void> _pickAndUploadImage(TextEditingController controller) async {
    final imagePicker = ImagePicker();
    final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) {
      return;
    }

    try {
      if (Supabase.instance.client.auth.currentUser == null) {
        await Supabase.instance.client.auth.signInWithPassword(
          email: 'christianhub.365@gmail.com',
          password: 'bakljabiznis1*',
        );
      }

      final bytes = await pickedFile.readAsBytes();
      final fileExt = pickedFile.path.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      const bucketName = 'slike';

      await Supabase.instance.client.storage.from(bucketName).uploadBinary(
            fileName,
            bytes,
            fileOptions: FileOptions(contentType: pickedFile.mimeType),
          );

      final imageUrl = await Supabase.instance.client.storage
          .from(bucketName)
          .createSignedUrl(fileName, 60 * 60 * 24 * 365 * 999);

      controller.text = imageUrl;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Greška pri upload-u slike: $e')),
        );
      }
    }
  }

  // Funkcija za odabir i upload MP3 fajla
  Future<void> _pickAndUploadAudio(TextEditingController controller) async {
    try {
      if (Supabase.instance.client.auth.currentUser == null) {
        await Supabase.instance.client.auth.signInWithPassword(
          email: 'christianhub.365@gmail.com',
          password: 'bakljabiznis1*',
        );
      }

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'aac', 'm4a'],
      );

      if (result == null) {
        return;
      }

      final pickedFile = result.files.single;
      final bytes =
          pickedFile.bytes ?? await File(pickedFile.path!).readAsBytes();
      final fileExt = pickedFile.extension ?? 'mp3';
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      const bucketName = 'mp3';

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Uploading audio file...'),
              ],
            ),
            duration: Duration(seconds: 30),
          ),
        );
      }

      await Supabase.instance.client.storage.from(bucketName).uploadBinary(
            fileName,
            bytes,
            fileOptions: FileOptions(
              contentType: _getAudioMimeType(fileExt),
            ),
          );

      final audioUrl = await Supabase.instance.client.storage
          .from(bucketName)
          .createSignedUrl(fileName, 60 * 60 * 24 * 365 * 999);

      controller.text = audioUrl;

      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Audio file is uploaded successfully! (${pickedFile.name})'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading audio file: $e')),
        );
      }
    }
  }

  String _getAudioMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'mp3':
        return 'audio/mpeg';
      case 'wav':
        return 'audio/wav';
      case 'aac':
        return 'audio/aac';
      case 'm4a':
        return 'audio/mp4';
      default:
        return 'audio/mpeg';
    }
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) return;

    final newTitle = titleCtrl.text.trim();

    // Check for duplicate title
    final isNewBook = widget.book == null;
    final titleChanged = !isNewBook && widget.book!.title != newTitle;

    if (isNewBook || titleChanged) {
      final query =
          await _booksRef.where('title', isEqualTo: newTitle).limit(1).get();

      if (query.docs.isNotEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Knjiga sa naslovom "$newTitle" već postoji.')),
          );
        }
        return;
      }
    }

    final payload = <String, dynamic>{
      if (widget.book != null) 'bookId': widget.book!.bookId,
      'title': newTitle,
      'author': authorCtrl.text.trim(),
      'description': descCtrl.text.trim(),
      'coverImageUrl': coverCtrl.text.trim(),
      'genres': genresCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      'summary': summaryCtrl.text
          .split('\n\n\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      'audioUrl': audioUrlCtrl.text.trim(),
      'impressions': null,
      'chapterCount': int.tryParse(chapterCountCtrl.text),
      'estimatedReadingTime': int.tryParse(ertCtrl.text),
      'aboutAuthor': aboutAuthorCtrl.text.trim(),
      'chapterTitles': chapterTitlesCtrl.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      'podcastUrl': podcastUrlCtrl.text.trim(),
      'lectureUrl': lectureUrlCtrl.text.trim(),
      'amazonUrl': amazonUrlCtrl.text.trim(),
    };

    try {
      final id = await _admin.upsertBook(payload);
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved (id: $id)')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: const TextScaler.linear(1.08)),
      child: Theme(
        data: _darkTheme(context),
        child: Scaffold(
          appBar: AppBar(
            title: Text(widget.book == null ? 'Create Book' : 'Edit Book'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: _saveBook,
                child: const Text('Save'),
              ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, c) {
                  final wide = c.maxWidth > 800;

                  if (wide) {
                    // Za široke ekrane, koristimo Row sa dvije kolone
                    final leftColumn = <Widget>[];
                    final rightColumn = <Widget>[];

                    final fields = [
                      TextFormField(
                        controller: titleCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Polje je obavezno'
                            : null,
                        decoration: const InputDecoration(labelText: 'Title'),
                      ),
                      TextFormField(
                        controller: authorCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Polje je obavezno'
                            : null,
                        decoration: const InputDecoration(labelText: 'Author'),
                      ),
                      TextFormField(
                        controller: coverCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) {
                          final val = (v ?? '').trim();
                          if (val.isEmpty) return 'Polje je obavezno';
                          return _urlRegex.hasMatch(val)
                              ? null
                              : 'Unesite važeći URL (http/https)';
                        },
                        decoration: InputDecoration(
                          labelText: 'Cover Image URL',
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.upload_file),
                            tooltip: 'Upload Image',
                            onPressed: () => _pickAndUploadImage(coverCtrl),
                          ),
                        ),
                      ),
                      TextFormField(
                        controller: descCtrl,
                        maxLines: 5,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Polje je obavezno'
                            : null,
                        decoration:
                            const InputDecoration(labelText: 'Description'),
                      ),
                      TextFormField(
                        controller: genresCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Polje je obavezno'
                            : null,
                        decoration: const InputDecoration(
                            labelText: 'Genres (comma separated)'),
                      ),
                      TextFormField(
                        controller: audioUrlCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) {
                          final val = (v ?? '').trim();
                          if (val.isEmpty) return 'Polje je obavezno';
                          return _urlRegex.hasMatch(val)
                              ? null
                              : 'Unesite važeći URL (http/https)';
                        },
                        decoration: InputDecoration(
                          labelText: 'Audio URL',
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.upload_file),
                            tooltip: 'Upload Audio',
                            onPressed: () => _pickAndUploadAudio(audioUrlCtrl),
                          ),
                        ),
                      ),
                      TextFormField(
                        controller: chapterCountCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) {
                          final val = (v ?? '').trim();
                          if (val.isEmpty) return 'Polje je obavezno';
                          final n = int.tryParse(val);
                          if (n == null) return 'Unesite broj (npr. 12)';
                          if (n < 0) return 'Broj ne može biti negativan';
                          return null;
                        },
                        decoration:
                            const InputDecoration(labelText: 'Chapter Count'),
                        keyboardType: TextInputType.number,
                      ),
                      TextFormField(
                        controller: ertCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) {
                          final val = (v ?? '').trim();
                          if (val.isEmpty) return 'Polje je obavezno';
                          final n = int.tryParse(val);
                          if (n == null) return 'Unesite broj (npr. 45)';
                          if (n < 0) return 'Broj ne može biti negativan';
                          return null;
                        },
                        decoration: const InputDecoration(
                            labelText: 'Estimated Reading Time (min)'),
                        keyboardType: TextInputType.number,
                      ),
                      TextFormField(
                        controller: aboutAuthorCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Polje je obavezno'
                            : null,
                        decoration:
                            const InputDecoration(labelText: 'About Author'),
                        maxLines: 6,
                      ),
                      TextFormField(
                        controller: podcastUrlCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) {
                          final val = (v ?? '').trim();
                          if (val.isEmpty) return null; // Nije obavezno
                          return _urlRegex.hasMatch(val)
                              ? null
                              : 'Unesite važeći URL (http/https)';
                        },
                        decoration: InputDecoration(
                          labelText: 'Podcast URL',
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.upload_file),
                            tooltip: 'Upload MP3',
                            onPressed: () =>
                                _pickAndUploadAudio(podcastUrlCtrl),
                          ),
                        ),
                      ),
                      TextFormField(
                        controller: lectureUrlCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) {
                          final val = (v ?? '').trim();
                          if (val.isEmpty) return null; // Nije obavezno
                          return _urlRegex.hasMatch(val)
                              ? null
                              : 'Unesite važeći URL (http/https)';
                        },
                        decoration:
                            const InputDecoration(labelText: 'Lecture URL'),
                      ),
                      TextFormField(
                        controller: amazonUrlCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) {
                          final val = (v ?? '').trim();
                          if (val.isEmpty) return null; // Nije obavezno
                          return _urlRegex.hasMatch(val)
                              ? null
                              : 'Unesite važeći URL (http/https)';
                        },
                        decoration:
                            const InputDecoration(labelText: 'Amazon URL'),
                      ),
                    ];

                    // Rasporediti polja u kolone naizmenjucno
                    for (int i = 0; i < fields.length; i++) {
                      if (i % 2 == 0) {
                        leftColumn.add(Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: fields[i],
                        ));
                      } else {
                        rightColumn.add(Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: fields[i],
                        ));
                      }
                    }

                    // Dodaj Summary polje u levu kolonu
                    leftColumn.add(Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: summaryCtrl,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Polje je obavezno'
                                : null,
                            decoration: const InputDecoration(
                                labelText:
                                    'Summary (one per line) Odvajaš sa 3 Entera !!!? impresija ?!!! '),
                            maxLines: 8,
                          ),
                          const SizedBox(height: 6),
                          _numberedPreview(summaryCtrl,
                              title:
                                  'Preview (ovde vidiš dal si lepo odvojio i kako je podeljeno)',
                              highlightImpressions: true),
                        ],
                      ),
                    ));

                    // Dodaj Chapter Titles polje u desnu kolonu
                    rightColumn.add(Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: chapterTitlesCtrl,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Polje je obavezno'
                                : null,
                            decoration: const InputDecoration(
                                labelText:
                                    'Chapter Titles (one per line) Odvajaš Enterom'),
                            maxLines: 8,
                          ),
                          const SizedBox(height: 6),
                          _numberedPreview(chapterTitlesCtrl,
                              title:
                                  'Preview (ovde vidiš dal si lepo odvojio i kako je podeljeno)'),
                        ],
                      ),
                    ));

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: leftColumn,
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(
                            children: rightColumn,
                          ),
                        ),
                      ],
                    );
                  } else {
                    // Za uže ekrane, koristimo jednu kolonu
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextFormField(
                            controller: titleCtrl,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Polje je obavezno'
                                : null,
                            decoration:
                                const InputDecoration(labelText: 'Title'),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextFormField(
                            controller: authorCtrl,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Polje je obavezno'
                                : null,
                            decoration:
                                const InputDecoration(labelText: 'Author'),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextFormField(
                            controller: coverCtrl,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) {
                              final val = (v ?? '').trim();
                              if (val.isEmpty) return 'Polje je obavezno';
                              return _urlRegex.hasMatch(val)
                                  ? null
                                  : 'Unesite važeći URL (http/https)';
                            },
                            decoration: InputDecoration(
                              labelText: 'Cover Image URL',
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.upload_file),
                                tooltip: 'Upload Image',
                                onPressed: () => _pickAndUploadImage(coverCtrl),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextFormField(
                            controller: descCtrl,
                            maxLines: 5,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Polje je obavezno'
                                : null,
                            decoration:
                                const InputDecoration(labelText: 'Description'),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextFormField(
                            controller: genresCtrl,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Polje je obavezno'
                                : null,
                            decoration: const InputDecoration(
                                labelText: 'Genres (comma separated)'),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextFormField(
                                controller: summaryCtrl,
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Polje je obavezno'
                                        : null,
                                decoration: const InputDecoration(
                                    labelText:
                                        'Summary (one per line) Odvajaš sa 3 Entera !!!? impresija ?!!! '),
                                maxLines: 8,
                              ),
                              const SizedBox(height: 6),
                              _numberedPreview(summaryCtrl,
                                  title:
                                      'Preview (ovde vidiš dal si lepo odvojio i kako je podeljeno)',
                                  highlightImpressions: true),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextFormField(
                            controller: audioUrlCtrl,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) {
                              final val = (v ?? '').trim();
                              if (val.isEmpty) return 'Polje je obavezno';
                              return _urlRegex.hasMatch(val)
                                  ? null
                                  : 'Unesite važeći URL (http/https)';
                            },
                            decoration: InputDecoration(
                              labelText: 'Audio URL',
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.upload_file),
                                tooltip: 'Upload Audio',
                                onPressed: () =>
                                    _pickAndUploadAudio(audioUrlCtrl),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextFormField(
                            controller: chapterCountCtrl,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) {
                              final val = (v ?? '').trim();
                              if (val.isEmpty) return 'Polje je obavezno';
                              final n = int.tryParse(val);
                              if (n == null) {
                                return 'Unesite broj (npr. 12)';
                              }
                              if (n < 0) {
                                return 'Broj ne može biti negativan';
                              }
                              return null;
                            },
                            decoration: const InputDecoration(
                                labelText: 'Chapter Count'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextFormField(
                            controller: ertCtrl,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) {
                              final val = (v ?? '').trim();
                              if (val.isEmpty) return 'Polje je obavezno';
                              final n = int.tryParse(val);
                              if (n == null) {
                                return 'Unesite broj (npr. 45)';
                              }
                              if (n < 0) {
                                return 'Broj ne može biti negativan';
                              }
                              return null;
                            },
                            decoration: const InputDecoration(
                                labelText: 'Estimated Reading Time (min)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextFormField(
                            controller: aboutAuthorCtrl,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Polje je obavezno'
                                : null,
                            decoration: const InputDecoration(
                                labelText: 'About Author'),
                            maxLines: 6,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextFormField(
                                controller: chapterTitlesCtrl,
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Polje je obavezno'
                                        : null,
                                decoration: const InputDecoration(
                                    labelText:
                                        'Chapter Titles (one per line) Odvajaš Enterom'),
                                maxLines: 8,
                              ),
                              const SizedBox(height: 6),
                              _numberedPreview(chapterTitlesCtrl,
                                  title:
                                      'Preview (ovde vidiš dal si lepo odvojio i kako je podeljeno)'),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextFormField(
                            controller: podcastUrlCtrl,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) {
                              final val = (v ?? '').trim();
                              if (val.isEmpty) return null; // Nije obavezno
                              return _urlRegex.hasMatch(val)
                                  ? null
                                  : 'Unesite važeći URL (http/https)';
                            },
                            decoration: InputDecoration(
                              labelText: 'Podcast URL',
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.upload_file),
                                tooltip: 'Upload MP3',
                                onPressed: () =>
                                    _pickAndUploadAudio(podcastUrlCtrl),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextFormField(
                            controller: lectureUrlCtrl,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) {
                              final val = (v ?? '').trim();
                              if (val.isEmpty) return null; // Nije obavezno
                              return _urlRegex.hasMatch(val)
                                  ? null
                                  : 'Unesite važeći URL (http/https)';
                            },
                            decoration: const InputDecoration(
                              labelText: 'Lecture URL',
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextFormField(
                            controller: amazonUrlCtrl,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (v) {
                              final val = (v ?? '').trim();
                              if (val.isEmpty) return null; // Nije obavezno
                              return _urlRegex.hasMatch(val)
                                  ? null
                                  : 'Unesite važeći URL (http/https)';
                            },
                            decoration: const InputDecoration(
                              labelText: 'Amazon URL',
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Renders a live, numbered preview of "one per line" fields.
  Widget _numberedPreview(
    TextEditingController controller, {
    String title =
        'Preview (ovde vidiš dal si lepo odvojio i kako je podeljeno)',
    bool highlightImpressions = false,
  }) {
    final scheme = Theme.of(context).colorScheme;

    // Stil za običan tekst
    final normalStyle = TextStyle(color: scheme.onSurface);
    // Stil za "impresije"
    final impressionStyle = TextStyle(
      color: scheme.secondary,
      fontStyle: FontStyle.italic,
      fontWeight: FontWeight.w600,
    );

    // Funkcija koja parsira jedan red i vraća listu TextSpan-ova
    List<TextSpan> buildTextSpans(String line) {
      if (!highlightImpressions) {
        return [TextSpan(text: line, style: normalStyle)];
      }

      final spans = <TextSpan>[];
      final regex = RegExp(r'!!!\?(.*?)\?!!!');
      int lastMatchEnd = 0;

      for (final match in regex.allMatches(line)) {
        // Dodaj tekst pre "impresije"
        if (match.start > lastMatchEnd) {
          spans.add(TextSpan(
            text: line.substring(lastMatchEnd, match.start),
            style: normalStyle,
          ));
        }
        // Dodaj "impresiju"
        spans.add(TextSpan(
          text: match.group(1)?.trim(), // Tekst unutar oznaka
          style: impressionStyle,
        ));
        lastMatchEnd = match.end;
      }

      // Dodaj preostali tekst nakon poslednje "impresije"
      if (lastMatchEnd < line.length) {
        spans.add(TextSpan(
          text: line.substring(lastMatchEnd),
          style: normalStyle,
        ));
      }

      return spans;
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final lines = controller.text
            .split('\n\n\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(growable: false);
        if (lines.isEmpty) {
          return const SizedBox.shrink();
        }
        return Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withOpacity(0.35),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: scheme.outlineVariant.withOpacity(0.6)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              ...List.generate(lines.length, (i) {
                final line = lines[i];
                final spans = buildTextSpans(line);

                // Proveravamo da li je ceo red impresija za potrebe razmaka
                final isFullImpressionLine =
                    spans.length == 1 && spans.first.style == impressionStyle;

                return Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: isFullImpressionLine ? 6 : 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text('${i + 1}.',
                            textAlign: TextAlign.right,
                            style: TextStyle(color: scheme.onSurfaceVariant)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RichText(
                          text: TextSpan(children: spans),
                        ),
                      )
                    ],
                  ),
                );
              })
            ],
          ),
        );
      },
    );
  }
}
