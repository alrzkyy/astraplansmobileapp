import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studdyappv2/services/gemini_library_service.dart';

class AstraLibraryReader extends StatefulWidget {
  final String bookTitle;
  const AstraLibraryReader({super.key, required this.bookTitle});

  @override
  State<AstraLibraryReader> createState() => _AstraLibraryReaderState();
}

class _AstraLibraryReaderState extends State<AstraLibraryReader> {
  final GeminiLibraryService _libraryService = GeminiLibraryService();
  final TextEditingController _searchController = TextEditingController();
  String _content =
      "Pustakawan Astra siap membantu Anda menemukan buku apapun. Gunakan bilah pencarian di atas.";
  int _currentPage = 1;
  bool _isLoading = false;
  bool _isSearching = false;
  bool _isDarkMode = true;
  String? _discoveredBookTitle;

  @override
  void initState() {
    super.initState();
    if (widget.bookTitle.isNotEmpty && widget.bookTitle != 'The Great Gatsby') {
      _loadFirstPart(widget.bookTitle);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFirstPart([String? title]) async {
    final bookToLoad = title ?? _discoveredBookTitle ?? widget.bookTitle;
    if (mounted) {
      setState(() {
        _isLoading = true;
        _discoveredBookTitle = bookToLoad;
      });
    }
    try {
      await _libraryService.startLibrary();
      final result = await _libraryService.startReading(bookToLoad);
      if (!mounted) return;
      setState(() {
        _content = result;
        _isLoading = false;
        _currentPage = 1;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _content = "⚠️ ${e.toString()}";
        _isLoading = false;
      });
    }
  }

  Future<void> _searchBook() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    if (mounted) {
      setState(() {
        _isSearching = true;
        _isLoading = true;
      });
    }

    try {
      await _libraryService.startLibrary();
      final result = await _libraryService.searchBook(query);
      if (!mounted) return;
      setState(() {
        _content = result;
        _discoveredBookTitle = query; // AI will confirm the actual title
        _isSearching = false;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _content = "⚠️ ${e.toString()}";
        _isSearching = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _nextPart() async {
    if (mounted) setState(() => _isLoading = true);
    final result = await _libraryService.continueReading();
    if (!mounted) return;
    setState(() {
      _content = result;
      _currentPage++;
      _isLoading = false;
    });
  }

  Future<void> _prevPart() async {
    if (_currentPage <= 1) return;
    if (mounted) setState(() => _isLoading = true);
    final result = await _libraryService.previousPart();
    if (!mounted) return;
    setState(() {
      _content = result;
      _currentPage--;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _isDarkMode
        ? const Color(0xFF1A1A1A)
        : const Color(0xFFF5F1E9);
    final textColor = _isDarkMode ? Colors.white70 : const Color(0xFF2C241D);

    return Scaffold(
      backgroundColor: bgColor,
      extendBody: true,
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              widget.bookTitle,
              style: GoogleFonts.lora(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: textColor,
              ),
            ),
            Text(
              "Bagian $_currentPage sedang dibaca",
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: textColor.withOpacity(0.5),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: textColor,
            ),
            onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
          ),
        ],
      ),
      body: Column(
        children: [
          // Elegant Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: Container(
              decoration: BoxDecoration(
                color: _isDarkMode
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: _isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.black.withOpacity(0.1),
                ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 15),
                  Icon(
                    Icons.search,
                    color: textColor.withOpacity(0.5),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: GoogleFonts.poppins(
                        color: textColor,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: "Cari buku atau penulis...",
                        hintStyle: GoogleFonts.poppins(
                          color: textColor.withOpacity(0.3),
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _searchBook(),
                    ),
                  ),
                  if (_isSearching)
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.blueAccent,
                        ),
                      ),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                      color: Colors.blueAccent,
                      onPressed: _searchBook,
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isLoading && !_isSearching)
                        _buildLoadingState(textColor)
                      else ...[
                        MarkdownBody(
                          data: _content,
                          styleSheet: MarkdownStyleSheet(
                            p: GoogleFonts.lora(
                              fontSize: 18,
                              color: textColor,
                              height: 1.6,
                            ),
                            h1: GoogleFonts.lora(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                            h2: GoogleFonts.lora(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                            blockquote: GoogleFonts.lora(
                              fontSize: 17,
                              fontStyle: FontStyle.italic,
                              color: textColor.withOpacity(0.8),
                            ),
                            blockquoteDecoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                  color: Colors.blueAccent,
                                  width: 4,
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Start Reading Button (Discovery Phase)
                        if (_discoveredBookTitle != null &&
                            !_isLoading &&
                            !_content.contains("Bab 1") &&
                            _currentPage == 1)
                          Padding(
                            padding: const EdgeInsets.only(top: 30),
                            child: Center(
                              child: ElevatedButton.icon(
                                onPressed: () => _loadFirstPart(),
                                icon: const Icon(Icons.menu_book_rounded),
                                label: const Text("Mulai Baca Bab 1"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.indigoAccent,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  elevation: 5,
                                ),
                              ),
                            ),
                          ),

                        // Pagination Controls (Inside Scroll View)
                        if (!_isLoading &&
                            _content.isNotEmpty &&
                            _discoveredBookTitle != null &&
                            (_content.contains("Bab") || _currentPage > 1))
                          Padding(
                            padding: const EdgeInsets.only(top: 40, bottom: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_currentPage > 1)
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ElevatedButton.icon(
                                        onPressed: _prevPart,
                                        icon: const Icon(Icons.navigate_before),
                                        label: const Text("Sebelumnya"),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.grey
                                              .withOpacity(0.2),
                                          foregroundColor: textColor,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 15,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: ElevatedButton.icon(
                                      onPressed: _nextPart,
                                      icon: const Icon(Icons.navigate_next),
                                      label: const Text("Selanjutnya"),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.indigo,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 15,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        elevation: 4,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // IMPORTANT: Safe space for Bottom Nav Bar overlap
                        const SizedBox(height: 120),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(Color color) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 100),
          CircularProgressIndicator(color: color),
          const SizedBox(height: 20),
          Text(
            "Pustakawan sedang mengambil bab berikutnya...",
            style: GoogleFonts.poppins(
              color: color.withOpacity(0.6),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
