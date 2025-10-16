import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_database/firebase_database.dart'; // Import Firebase Realtime Database
import 'package:intl/intl.dart'; // For formatting dates

// Assuming 'illakkiyam_notes.dart' is a separate page for adding new notes.
// I'll keep the navigation commented out for now, as that page wasn't provided.
import 'illakkiyam_notes.dart'; 

class BlueTheme {
  static const Color primaryBlue = Color(0xFF1E3A8A);
  static const Color lightBlue = Color(0xFF3B82F6);
  static const Color accentBlue = Color(0xFF60A5FA);
  static const Color backgroundBlue = Color(0xFFEFF6FF);
  static const Color cardBlue = Color(0xFFDBEAFE);
  static const Color darkBlue = Color(0xFF1E40AF);
  static const Color gradientStart = Color(0xFF3B82F6);
  static const Color gradientEnd = Color(0xFF1D4ED8);
}

class IllakkiyamPage extends StatefulWidget {
  const IllakkiyamPage({super.key});

  @override
  State<IllakkiyamPage> createState() => _IllakkiyamPageState();
}

class _IllakkiyamPageState extends State<IllakkiyamPage> {
  // Reference to the 'illakkiyam_notes' node in your Realtime Database
  // Ensure your Firebase project is set up and initialized as per FlutterFire documentation.
  final DatabaseReference _notesRef = FirebaseDatabase.instance.ref('illakkiyam_notes');
  
  List<Map<String, dynamic>> _realtimeDocuments = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedCategory = 'அனைத்தும்';

  @override
  void initState() {
    super.initState();
    _listenForNotes(); // Start listening for data changes
  }

  void _listenForNotes() {
    _notesRef.onValue.listen((event) {
      final data = event.snapshot.value;
      List<Map<String, dynamic>> fetchedNotes = [];
      if (data != null && data is Map) {
        // Iterate through the map to get individual notes
        data.forEach((key, value) {
          if (value is Map<dynamic, dynamic>) { // Ensure value is a map
            // Add the Realtime Database key as 'id' to each document
            // Convert dynamic map to Map<String, dynamic> for type safety
            fetchedNotes.add({'id': key, ...value.cast<String, dynamic>()});
          }
        });
      }
      setState(() {
        _realtimeDocuments = fetchedNotes;
        _isLoading = false;
        _errorMessage = null;
      });
    }, onError: (error) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'தரவுகளைப் பெற முடியவில்லை: ${error.toString()}'; // Unable to retrieve data
      });
      print('Error fetching Realtime Database notes: $error');
    });
  }

  // Filter documents based on selected category
  List<Map<String, dynamic>> get _filteredDocuments {
    if (_selectedCategory == 'அனைத்தும்') {
      return _realtimeDocuments;
    }
    return _realtimeDocuments.where((doc) => doc['category'] == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              BlueTheme.backgroundBlue,
              Colors.white,
              BlueTheme.cardBlue,
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  FadeInUp(
                    duration: const Duration(milliseconds: 600),
                    child: _buildStatsSection(),
                  ),
                  const SizedBox(height: 24),
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    duration: const Duration(milliseconds: 600),
                    child: _buildCategoryFilter(),
                  ),
                  const SizedBox(height: 24),
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    duration: const Duration(milliseconds: 600),
                    child: _buildDocumentsSection(),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FadeInUp(
        delay: const Duration(milliseconds: 800),
        duration: const Duration(milliseconds: 600),
        child: FloatingActionButton.extended(
          onPressed: () {
            // Navigate to the page for adding new notes
            // You'll need to uncomment this and ensure IllakkiyamNotesPage is defined and imported
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const IllakkiyamNotesPage(),
              ),
            );
             ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('புதிய குறிப்புகளை சேர்க்கும் அம்சம் (செயல்படுத்தப்பட்டத்து)')),
            );
          },
          backgroundColor: BlueTheme.lightBlue,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'சேர்க்க', // Add
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      leading: FadeInLeft(
        duration: const Duration(milliseconds: 600),
        child: Container(
          margin: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      actions: [
        FadeInRight(
          duration: const Duration(milliseconds: 600),
          child: Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.search, color: Colors.white),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('தேடல் அம்சம் விரைவில்...')), // Search feature coming soon
                );
              },
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                BlueTheme.gradientStart,
                BlueTheme.gradientEnd,
              ],
            ),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
        ),
        title: FadeInDown(
          duration: const Duration(milliseconds: 600),
          child: const Text(
            "இலக்கியக் குறிப்புகள்", // Literary Notes
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
        centerTitle: true,
      ),
    );
  }

  Widget _buildStatsSection() {
    int totalDocuments = _realtimeDocuments.length;
    // 'pages' and 'size' are not available in your current RTDB structure.
    // They are shown as N/A (not applicable) for now.
    // If you add these fields to your RTDB documents, you can calculate them here.
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, BlueTheme.cardBlue.withOpacity(0.3)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: BlueTheme.accentBlue.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [BlueTheme.lightBlue, BlueTheme.primaryBlue],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.description, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'உங்கள் ஆவணங்கள்', // Your Documents
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: BlueTheme.darkBlue,
                      ),
                    ),
                    Text(
                      'மொத்தம் $totalDocuments ஆவணங்கள் உள்ளன', // Total X documents available
                      style: TextStyle(
                        fontSize: 12,
                        color: BlueTheme.darkBlue.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildStatCard('$totalDocuments', 'ஆவணங்கள்', Icons.description, Colors.orange), // Documents
              const SizedBox(width: 12),
              _buildStatCard('N/A', 'பக்கங்கள்', Icons.auto_stories, Colors.green), // Pages - N/A from RTDB
              const SizedBox(width: 12),
              _buildStatCard('N/A', 'MB அளவு', Icons.storage, Colors.purple), // MB Size - N/A from RTDB
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: BlueTheme.darkBlue,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: BlueTheme.darkBlue.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    // Dynamically get categories from your fetched documents
    Set<String> categoriesSet = {};
    for (var doc in _realtimeDocuments) {
      if (doc['category'] is String && (doc['category'] as String).isNotEmpty) {
        categoriesSet.add(doc['category'] as String);
      }
    }
    // Convert to list, add 'அனைத்தும்', and sort for consistent order
    final categories = ['அனைத்தும்', ...categoriesSet.toList()..sort()];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'பிரிவுகள்', // Categories
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: BlueTheme.darkBlue,
            ),
          ),
        ),
        SizedBox(
          height: 45,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = _selectedCategory == category;
              
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilterChip(
                  label: Text(
                    category,
                    style: TextStyle(
                      color: isSelected ? Colors.white : BlueTheme.darkBlue,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                  backgroundColor: Colors.white,
                  selectedColor: BlueTheme.lightBlue,
                  checkmarkColor: Colors.white,
                  elevation: 2,
                  shadowColor: BlueTheme.lightBlue.withOpacity(0.3),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected ? BlueTheme.lightBlue : BlueTheme.accentBlue.withOpacity(0.3),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ஆவணங்கள்', // Documents
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: BlueTheme.darkBlue,
                ),
              ),
              Text(
                '${_filteredDocuments.length} ஆவணங்கள்', // X Documents
                style: TextStyle(
                  fontSize: 14,
                  color: BlueTheme.darkBlue.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
        _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'பிழை: $_errorMessage', // Error: $_errorMessage
                        style: const TextStyle(fontSize: 16, color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : _filteredDocuments.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Text(
                            'குறிப்புகள் எதுவும் இல்லை.', // No notes found
                            style: TextStyle(fontSize: 16, color: BlueTheme.darkBlue.withOpacity(0.6)),
                          ),
                        ),
                      )
                    : Column(
                        children: _filteredDocuments.asMap().entries.map((entry) {
                          final index = entry.key;
                          final document = entry.value;
                          return FadeInUp(
                            delay: Duration(milliseconds: 100 * index),
                            duration: const Duration(milliseconds: 600),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _buildDocumentCard(document),
                            ),
                          );
                        }).toList(),
                      ),
      ],
    );
  }

  Widget _buildDocumentCard(Map<String, dynamic> document) {
    // Safely access fields and provide default values
    final String title = document['title'] as String? ?? 'தலைப்பு இல்லை';
    final String author = document['author'] as String? ?? 'அறியப்படவில்லை';
    final String thumbnailUrl = document['thumbnailUrl'] as String? ?? '';
    final String documentFileName = document['documentFileName'] as String? ?? 'N/A';
    final String category = document['category'] as String? ?? 'வகைப்படுத்தப்படவில்லை';

    String formattedDate = 'N/A';
    if (document['timestamp'] is int) {
      try {
        DateTime date = DateTime.fromMillisecondsSinceEpoch(document['timestamp'] as int);
        formattedDate = DateFormat('yyyy-MM-dd').format(date);
      } catch (e) {
        print('Error parsing timestamp: $e');
      }
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, BlueTheme.cardBlue.withOpacity(0.3)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(
          color: BlueTheme.accentBlue.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            _showDocumentDetails(document);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 80,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade200,
                    image: DecorationImage(
                      // Use NetworkImage for thumbnailUrl, fallback to placeholder asset
                      image: thumbnailUrl.isNotEmpty
                          ? NetworkImage(thumbnailUrl) as ImageProvider
                          : const AssetImage('assets/images/placeholder.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: BlueTheme.darkBlue,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ஆசிரியர்: $author', // Author
                        style: TextStyle(
                          fontSize: 12,
                          color: BlueTheme.darkBlue.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildInfoChip(
                            Icons.date_range,
                            formattedDate,
                            Colors.blue,
                          ),
                          const SizedBox(width: 8),
                          _buildInfoChip(
                            Icons.insert_drive_file, // Using a more generic file icon
                            documentFileName,
                            Colors.green,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildInfoChip(
                            Icons.category,
                            category,
                            Colors.purple,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: BlueTheme.lightBlue.withOpacity(0.7),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Flexible( // Use Flexible to prevent overflow for long text
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: 12,
            ),
            const SizedBox(width: 4),
            Expanded( // Use Expanded for the Text widget inside Flexible
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis, // Handle overflow
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDocumentDetails(Map<String, dynamic> document) {
    // Safely access fields for the details view
    final String title = document['title'] as String? ?? 'தலைப்பு இல்லை';
    final String author = document['author'] as String? ?? 'அறியப்படவில்லை';
    final String category = document['category'] as String? ?? 'வகைப்படுத்தப்படவில்லை';
    final String thumbnailUrl = document['thumbnailUrl'] as String? ?? '';
    final String documentFileName = document['documentFileName'] as String? ?? 'N/A';
    final String uploaderName = document['uploaderName'] as String? ?? 'அறியப்படவில்லை';
    final String documentUrl = document['documentUrl'] as String? ?? ''; // This is for actual download

    String formattedDate = 'N/A';
    if (document['timestamp'] is int) {
      try {
        DateTime date = DateTime.fromMillisecondsSinceEpoch(document['timestamp'] as int);
        formattedDate = DateFormat('yyyy-MM-dd HH:mm').format(date); // More detailed date
      } catch (e) {
        print('Error parsing timestamp: $e');
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, BlueTheme.cardBlue.withOpacity(0.3)],
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 50,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 100,
                          height: 130,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.grey.shade200,
                            image: DecorationImage(
                              image: thumbnailUrl.isNotEmpty
                                  ? NetworkImage(thumbnailUrl) as ImageProvider
                                  : const AssetImage('assets/images/placeholder.png'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: BlueTheme.darkBlue,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'ஆசிரியர்: $author', // Author
                                style: TextStyle(
                                  fontSize: 14,
                                  color: BlueTheme.darkBlue.withOpacity(0.7),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'பகுப்பு: $category', // Category
                                style: TextStyle(
                                  fontSize: 14,
                                  color: BlueTheme.darkBlue.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildDetailItem(
                                Icons.person, // Uploader details
                                uploaderName,
                                'பதிவேற்றியவர்', // Uploader
                                Colors.brown,
                              ),
                              _buildDetailItem(
                                Icons.file_present,
                                documentFileName,
                                'கோப்பு பெயர்', // File Name
                                Colors.blue,
                              ),
                              _buildDetailItem(
                                Icons.date_range,
                                formattedDate,
                                'பதிவேற்றம்', // Uploaded on
                                Colors.green,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'ஆவண விவரம்', // Document Details
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: BlueTheme.darkBlue,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'இது $category பிரிவைச் சேர்ந்த ஒரு இலக்கியக் குறிப்பு. இது $author எழுதியது. கோப்பு பெயர்: "$documentFileName". பதிவேற்றியவர்: $uploaderName.',
                      // This is a literary note from the $category category. It was written by $author. File name: "$documentFileName". Uploaded by: $uploaderName.
                      style: TextStyle(
                        fontSize: 14,
                        color: BlueTheme.darkBlue.withOpacity(0.8),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          if (documentUrl.isNotEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('"${document['title']}" பதிவிறக்குகிறது...'), // Downloading...
                                backgroundColor: Colors.green,
                              ),
                            );
                            // TODO: Implement actual file download logic here
                            // You would use a package like 'url_launcher' or 'flutter_downloader'
                            // For example, with url_launcher:
                            // launchUrl(Uri.parse(documentUrl));
                          } else {
                             ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('பதிவிறக்கக் கோப்பு கிடைக்கவில்லை.'), // Download file not available
                                backgroundColor: Colors.orange,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BlueTheme.lightBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 4,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.download,
                              color: Colors.white,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'பதிவிறக்கம்', // Download
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String value, String label, Color color) {
    return Expanded( // Use Expanded to ensure even spacing in a Row
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 14, // Adjusted font size to fit more text
              fontWeight: FontWeight.bold,
              color: BlueTheme.darkBlue,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: BlueTheme.darkBlue.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
