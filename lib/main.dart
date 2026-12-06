import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:shared_preferences/shared_preferences.dart';

const sky = Color(0xFFA8C6D8);
const softWhite = Color(0xFFF2F7FA);
const powder = Color(0xFFDCEAF1);
const steel = Color(0xFF63879D);
const navy = Color(0xFF24384B);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LuviApp());
}

class Book {
  final String title;
  final String path;
  final int lastPage;

  const Book({required this.title, required this.path, this.lastPage = 1});

  Map<String, dynamic> toJson() => {
    'title': title,
    'path': path,
    'lastPage': lastPage,
  };

  factory Book.fromJson(Map<String, dynamic> json) => Book(
    title: json['title'] as String,
    path: json['path'] as String,
    lastPage: (json['lastPage'] as int?) ?? 1,
  );
}

class LuviApp extends StatelessWidget {
  const LuviApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LUVI Reading Space',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: softWhite,
        colorScheme: ColorScheme.fromSeed(seedColor: steel, surface: softWhite),
        appBarTheme: const AppBarTheme(
          backgroundColor: softWhite,
          foregroundColor: navy,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Book> books = [];
  bool loading = true;
  int tab = 0;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('luvi_books');
    if (raw != null) {
      final list = (jsonDecode(raw) as List)
          .map((e) => Book.fromJson(Map<String, dynamic>.from(e)))
          .where((b) => File(b.path).existsSync())
          .toList();
      if (mounted) setState(() => books = list);
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _saveBooks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'luvi_books',
      jsonEncode(books.map((b) => b.toJson()).toList()),
    );
  }

  Future<void> _addPdf() async {
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (picked == null || picked.path == null) return;

      final source = File(picked.path!);
      final appDir = await getApplicationDocumentsDirectory();
      final booksDir = Directory('${appDir.path}/luvi_books');
      if (!await booksDir.exists()) await booksDir.create(recursive: true);

      final safeName = '${DateTime.now().millisecondsSinceEpoch}_${picked.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_')}';
      final saved = await source.copy('${booksDir.path}/$safeName');
      final book = Book(title: picked.name.replaceAll(RegExp(r'\.pdf$', caseSensitive: false), ''), path: saved.path);

      setState(() => books = [book, ...books]);
      await _saveBooks();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF berhasil ditambahkan ke perpustakaan LUVI.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF belum bisa ditambahkan: $e')),
      );
    }
  }

  void _openBook(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReaderPage(
          book: book,
          onPageChanged: (page) async {
            final index = books.indexWhere((b) => b.path == book.path);
            if (index >= 0) {
              books[index] = Book(title: book.title, path: book.path, lastPage: page);
              await _saveBooks();
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLibrary = tab == 1;
    return Scaffold(
      appBar: AppBar(
        title: const Text('LUVI', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2, fontSize: 24)),
        actions: [
          IconButton(
            onPressed: _addPdf,
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Tambah PDF',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: steel))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFDCEAF1), Color(0xFFEAF2F6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('A little time for yourself', style: TextStyle(color: navy, fontSize: 21, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      const Text('Your little corner of knowledge.', style: TextStyle(color: steel)),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _addPdf,
                        icon: const Icon(Icons.upload_file_rounded),
                        label: const Text('Add a PDF book'),
                        style: FilledButton.styleFrom(backgroundColor: steel, foregroundColor: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(isLibrary ? 'My Library' : 'Continue Reading', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: navy)),
                    Text('${books.length} PDF', style: const TextStyle(color: steel)),
                  ],
                ),
                const SizedBox(height: 12),
                if (books.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                    child: const Column(
                      children: [
                        Icon(Icons.menu_book_rounded, size: 42, color: sky),
                        SizedBox(height: 12),
                        Text('Your reading space is waiting', style: TextStyle(fontWeight: FontWeight.w700, color: navy)),
                        SizedBox(height: 6),
                        Text('Tambahkan buku PDF pertamamu untuk mulai membaca.', textAlign: TextAlign.center, style: TextStyle(color: steel)),
                      ],
                    ),
                  )
                else
                  ...books.map((book) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      tileColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      leading: Container(
                        width: 48,
                        height: 58,
                        decoration: BoxDecoration(color: powder, borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.picture_as_pdf_rounded, color: steel, size: 28),
                      ),
                      title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, color: navy)),
                      subtitle: Text('Terakhir dibuka: halaman ${book.lastPage}', style: const TextStyle(color: steel, fontSize: 12)),
                      trailing: const Icon(Icons.chevron_right_rounded, color: steel),
                      onTap: () => _openBook(book),
                    ),
                  )),
                const SizedBox(height: 18),
                const Text('Made for your quiet reading moments 💙', textAlign: TextAlign.center, style: TextStyle(color: steel, fontSize: 12)),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        backgroundColor: Colors.white,
        indicatorColor: powder,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.library_books_outlined), selectedIcon: Icon(Icons.library_books_rounded), label: 'Library'),
          NavigationDestination(icon: Icon(Icons.bookmark_border_rounded), label: 'Saved'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}

class ReaderPage extends StatelessWidget {
  final Book book;
  final ValueChanged<int> onPageChanged;

  const ReaderPage({super.key, required this.book, required this.onPageChanged});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Bookmark akan hadir pada pembaruan berikutnya.')),
            ),
            icon: const Icon(Icons.bookmark_border_rounded),
          ),
        ],
      ),
      body: PdfViewer.file(
        File(book.path),
        initialPageNumber: book.lastPage,
        params: PdfViewerParams(
          onPageChanged: (page) {
            if (page != null) onPageChanged(page);
          },
          backgroundColor: const Color(0xFFE8EEF2),
        ),
      ),
    );
  }
}
