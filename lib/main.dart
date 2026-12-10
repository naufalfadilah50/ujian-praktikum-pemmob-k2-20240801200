import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'l10n/app_localizations.dart';
import 'models/book.dart';
import 'services/book_service.dart';

const String kStudentNim = '20240801200';
const String kStudentName = 'Muhammad Naufal Fadhilah';
const String kNimCategory = 'Genap';
const String kPaketSoal = 'Paket 1 - Katalog Buku';

const double kFallbackLatitude = -6.1835;
const double kFallbackLongitude = 106.9735;

void main() {
  runApp(const BookCatalogApp());
}

class BookCatalogApp extends StatefulWidget {
  const BookCatalogApp({super.key});

  @override
  State<BookCatalogApp> createState() => _BookCatalogAppState();
}

class _BookCatalogAppState extends State<BookCatalogApp> {
  Locale _locale = const Locale('id');
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
      _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _changeLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Katalog Buku - $kStudentNim',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      themeMode: _themeMode,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          primary: Colors.indigo,
          secondary: Colors.blue,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          primary: Colors.indigoAccent,
          secondary: Colors.lightBlueAccent,
          brightness: Brightness.dark,
        ),
      ),
      home: SplashOnboardingPage(
        onEnterApp: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => MainShellPage(
                locale: _locale,
                themeMode: _themeMode,
                onToggleTheme: _toggleTheme,
                onChangeLocale: _changeLocale,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 1. Halaman Splash / Onboarding
class SplashOnboardingPage extends StatelessWidget {
  final VoidCallback onEnterApp;

  const SplashOnboardingPage({super.key, required this.onEnterApp});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade800, Colors.blue.shade500],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book_rounded, size: 84, color: Colors.white),
            const SizedBox(height: 20),
            const Text(
              'Katalog Buku',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'NIM: $kStudentNim ($kNimCategory)',
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 4),
            const Text(
              kPaketSoal,
              style: TextStyle(fontSize: 14, color: Colors.white70),
            ),
            const SizedBox(height: 36),
            FilledButton.icon(
              onPressed: onEnterApp,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Masuk ke Aplikasi'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.indigo.shade900,
                padding:
                const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Container Utama (Halaman 2, 3, 5) + akses Halaman 4 (Detail)
class MainShellPage extends StatefulWidget {
  final Locale locale;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final ValueChanged<Locale> onChangeLocale;

  const MainShellPage({
    super.key,
    required this.locale,
    required this.themeMode,
    required this.onToggleTheme,
    required this.onChangeLocale,
  });

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  final BookService _bookService = BookService();
  List<Book> _books = [];
  bool _isLoading = true;
  int _currentNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _initBooks();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _initBooks() async {
    setState(() => _isLoading = true);
    try {
      final localBooks = await _bookService.loadLocalBooks();
      if (localBooks.isNotEmpty) {
        setState(() => _books = localBooks);
      } else {
        final apiBooks = await _bookService.fetchInitialBooksFromApi();
        await _bookService.saveLocalBooks(apiBooks);
        setState(() => _books = apiBooks);
      }
    } catch (e) {
      _showSnack('Terjadi kesalahan memuat data: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleAddBook(
      String title, String author, double lat, double lng) async {
    setState(() => _isLoading = true);
    try {
      final created = await _bookService.createBook(
        title: title,
        author: author,
        latitude: lat,
        longitude: lng,
        nim: kStudentNim,
      );
      final updated = [created, ..._books];
      await _bookService.saveLocalBooks(updated);
      setState(() {
        _books = updated;
        _currentNavIndex = 0;
      });
      _showSnack('Buku berhasil ditambahkan');
    } catch (e) {
      _showSnack('Gagal menambah buku: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleDeleteBook(Book book) async {
    setState(() => _isLoading = true);
    try {
      await _bookService.deleteBook(book.id);
      final updated = _books.where((item) => item.id != book.id).toList();
      await _bookService.saveLocalBooks(updated);
      setState(() => _books = updated);
      _showSnack('Buku "${book.title}" dihapus');
    } catch (e) {
      _showSnack('Gagal menghapus buku: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleToggleReadStatus(Book book) async {
    setState(() => _isLoading = true);
    try {
      final updatedList = _books.map((item) {
        if (item.id == book.id) {
          return item.copyWith(isRead: !item.isRead);
        }
        return item;
      }).toList();
      await _bookService.saveLocalBooks(updatedList);
      setState(() => _books = updatedList);
      _showSnack('Status baca diperbarui');
    } catch (e) {
      _showSnack('Gagal memperbarui status baca: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final String appBarTitle = '${l10n.bookCatalog} - $kStudentNim';

    final pages = [
      BookCatalogHomePage(
        books: _books,
        isLoading: _isLoading,
        onDelete: _handleDeleteBook,
        onOpenDetail: (book) async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BookDetailPage(
                bookId: book.id,
                booksProvider: () => _books.firstWhere(
                      (b) => b.id == book.id,
                  orElse: () => book,
                ),
                onToggleRead: () => _handleToggleReadStatus(book),
              ),
            ),
          );
          setState(() {});
        },
      ),
      AddBookPage(
        isSubmitting: _isLoading,
        onSubmitBook: _handleAddBook,
      ),
      SummarySettingsPage(
        books: _books,
        locale: widget.locale,
        onChangeLocale: widget.onChangeLocale,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle),
        actions: [
          IconButton(
            tooltip: l10n.darkMode,
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.themeMode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: pages[_currentNavIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentNavIndex,
        onDestinationSelected: (index) =>
            setState(() => _currentNavIndex = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.grid_view),
            label: l10n.bookCatalog,
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_circle_outline),
            label: l10n.addBook,
          ),
          const NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            label: 'Ringkasan',
          ),
        ],
      ),
    );
  }
}

/// 2. Halaman Utama Katalog Buku (GridView 2 Kolom untuk NIM Genap)
class BookCatalogHomePage extends StatelessWidget {
  final List<Book> books;
  final bool isLoading;
  final ValueChanged<Book> onDelete;
  final ValueChanged<Book> onOpenDetail;

  const BookCatalogHomePage({
    super.key,
    required this.books,
    required this.isLoading,
    required this.onDelete,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (books.isEmpty) {
      return const Center(child: Text('Belum ada buku dalam katalog.'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        return Card(
          elevation: 2,
          child: InkWell(
            onTap: () => onOpenDetail(book),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Chip(
                    label: Text(
                      book.isRead ? l10n.read : l10n.notRead,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => onDelete(book),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: Text(l10n.delete),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 3. Halaman Tambah Buku Baru + LBS
class AddBookPage extends StatefulWidget {
  final bool isSubmitting;
  final void Function(String title, String author, double lat, double lng)
  onSubmitBook;

  const AddBookPage({
    super.key,
    required this.isSubmitting,
    required this.onSubmitBook,
  });

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _AddBookPageState extends State<AddBookPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();

  double _latitude = kFallbackLatitude;
  double _longitude = kFallbackLongitude;
  bool _fetchingLocation = false;
  String _locationStatus = 'Koordinat fallback kampus siap';

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  Future<void> _fetchCurrentLocation() async {
    setState(() => _fetchingLocation = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _latitude = kFallbackLatitude;
          _longitude = kFallbackLongitude;
          _locationStatus = 'GPS nonaktif, menggunakan koordinat kampus';
        });
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          _latitude = kFallbackLatitude;
          _longitude = kFallbackLongitude;
          _locationStatus = 'Izin lokasi ditolak, menggunakan koordinat kampus';
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings:
        const LocationSettings(accuracy: LocationAccuracy.high),
      );

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationStatus = 'Lokasi GPS berhasil diambil';
      });
    } catch (_) {
      setState(() {
        _latitude = kFallbackLatitude;
        _longitude = kFallbackLongitude;
        _locationStatus = 'Fallback koordinat kampus diterapkan';
      });
    } finally {
      if (mounted) setState(() => _fetchingLocation = false);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmitBook(
      _titleController.text.trim(),
      _authorController.text.trim(),
      _latitude,
      _longitude,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: l10n.title,
                hintText: l10n.enterBookTitle,
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.enterBookTitle;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _authorController,
              decoration: InputDecoration(
                labelText: l10n.author,
                hintText: l10n.enterAuthorName,
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.enterAuthorName;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.location,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text('Lat: $_latitude, Lng: $_longitude'),
                    const SizedBox(height: 4),
                    Text(
                      _locationStatus,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _fetchingLocation ? null : _fetchCurrentLocation,
                      icon: _fetchingLocation
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Icon(Icons.my_location),
                      label: const Text('Ambil Koordinat Lokasi LBS'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: widget.isSubmitting ? null : _submit,
              icon: widget.isSubmitting
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Icon(Icons.save),
              label: Text(l10n.addBook),
            ),
          ],
        ),
      ),
    );
  }
}

/// 4. Halaman Detail Buku
class BookDetailPage extends StatelessWidget {
  final int bookId;
  final Book Function() booksProvider;
  final VoidCallback onToggleRead;

  const BookDetailPage({
    super.key,
    required this.bookId,
    required this.booksProvider,
    required this.onToggleRead,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final book = booksProvider();

    return Scaffold(
      appBar: AppBar(
        title: Text('${book.title} - $kStudentNim'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              book.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('${l10n.author}: ${book.author}'),
            const SizedBox(height: 8),
            Text(
              '${l10n.readingStatus}: ${book.isRead ? l10n.read : l10n.notRead}',
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.location}: ${book.latitude}, ${book.longitude}',
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onToggleRead,
                icon: const Icon(Icons.check_circle_outline),
                label: Text(
                  book.isRead
                      ? 'Tandai ${l10n.notRead}'
                      : 'Tandai ${l10n.read}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 5. Halaman Ringkasan & Statistik / Pengaturan
class SummarySettingsPage extends StatelessWidget {
  final List<Book> books;
  final Locale locale;
  final ValueChanged<Locale> onChangeLocale;

  const SummarySettingsPage({
    super.key,
    required this.books,
    required this.locale,
    required this.onChangeLocale,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final int readCount = countReadBooks(books);
    final int unreadCount = books.length - readCount;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.person),
            title: const Text(kStudentName),
            subtitle:
            const Text('NIM: $kStudentNim ($kNimCategory) • $kPaketSoal'),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        '$readCount',
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(l10n.read),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        '$unreadCount',
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(l10n.notRead),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Bahasa / Language (ID / EN)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'id', label: Text('Indonesia (ID)')),
            ButtonSegment(value: 'en', label: Text('English (EN)')),
          ],
          selected: {locale.languageCode},
          onSelectionChanged: (values) {
            onChangeLocale(Locale(values.first));
          },
        ),
      ],
    );
  }
}