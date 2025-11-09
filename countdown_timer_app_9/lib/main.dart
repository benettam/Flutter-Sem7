import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const UpdateBooksApp());
}

class UpdateBooksApp extends StatelessWidget {
  const UpdateBooksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Update Book Copies - Firestore',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const UpdateBooksScreen(),
    );
  }
}

class UpdateBooksScreen extends StatefulWidget {
  const UpdateBooksScreen({super.key});

  @override
  State<UpdateBooksScreen> createState() => _UpdateBooksScreenState();
}

class _UpdateBooksScreenState extends State<UpdateBooksScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _copiesController = TextEditingController();

  // Holds the found document id and data
  String? _foundDocId;
  Map<String, dynamic>? _foundData;
  String _message = "";

  // Search book by title (exact match)
  Future<void> _searchBook() async {
    final title = _searchController.text.trim();
    if (title.isEmpty) {
      setState(() {
        _message = "Please enter a book title";
        _foundDocId = null;
        _foundData = null;
      });
      return;
    }

    try {
      final q = await FirebaseFirestore.instance
          .collection('books')
          .where('title', isEqualTo: title)
          .limit(1)
          .get();

      if (q.docs.isEmpty) {
        setState(() {
          _message = "Book not found";
          _foundDocId = null;
          _foundData = null;
        });
      } else {
        final doc = q.docs.first;
        setState(() {
          _foundDocId = doc.id;
          _foundData = doc.data() as Map<String, dynamic>;
          _message = "Book found";
          _copiesController.text = (_foundData!['copies'] ?? 0).toString();
        });
      }
    } catch (e) {
      setState(() {
        _message = "Error: $e";
        _foundDocId = null;
        _foundData = null;
      });
    }
  }

  // Update copies for the found document
  Future<void> _updateCopies() async {
    if (_foundDocId == null) {
      setState(() {
        _message = "Search and select a book first";
      });
      return;
    }
    final newCopies = int.tryParse(_copiesController.text.trim());
    if (newCopies == null || newCopies < 0) {
      setState(() {
        _message = "Enter a valid non-negative integer for copies";
      });
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('books')
          .doc(_foundDocId)
          .update({'copies': newCopies});

      // Fetch updated doc to show current data
      final doc = await FirebaseFirestore.instance
          .collection('books')
          .doc(_foundDocId)
          .get();

      setState(() {
        _foundData = doc.data() as Map<String, dynamic>;
        _message = "Updated successfully";
      });
    } catch (e) {
      setState(() {
        _message = "Update failed: $e";
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _copiesController.dispose();
    super.dispose();
  }

  Widget _buildResultCard() {
    if (_foundData == null) return const SizedBox.shrink();
    final title = _foundData!['title'] ?? '';
    final author = _foundData!['author'] ?? '';
    final copies = _foundData!['copies'] ?? 0;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$title — $author', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Copies Available: $copies', style: TextStyle(fontSize: 16, color: copies == 0 ? Colors.red : Colors.black)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Book Copies (Firestore)'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search field
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Enter Book Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            // Buttons: Search
            Row(
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.search),
                  label: const Text('Search'),
                  onPressed: _searchBook,
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.clear),
                  label: const Text('Clear'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                    _copiesController.clear();
                    setState(() {
                      _foundDocId = null;
                      _foundData = null;
                      _message = "";
                    });
                  },
                ),
              ],
            ),

            // Result card
            _buildResultCard(),

            // Copies field (editable if a book found)
            TextField(
              controller: _copiesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Updated Copies',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Update button
            ElevatedButton.icon(
              icon: const Icon(Icons.update),
              label: const Text('Update Copies'),
              onPressed: _updateCopies,
            ),

            const SizedBox(height: 12),
            if (_message.isNotEmpty)
              Text(
                _message,
                style: TextStyle(
                  color: _message.toLowerCase().contains('error') || _message.toLowerCase().contains('failed') || _message == 'Book not found' ? Colors.red : Colors.green[700],
                  fontSize: 15,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
