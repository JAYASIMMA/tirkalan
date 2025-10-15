// exam_resources_page.dart
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdfrx/pdfrx.dart'; // Import the PDF viewer package
import 'package:http/http.dart' as http; // For downloading
import 'package:path_provider/path_provider.dart'; // For getting storage directory
import 'package:permission_handler/permission_handler.dart'; // For storage permissions
import 'dart:io';

// --- Theme Definition ---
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

// --- Main Exam Resources Page - Shows all uploaded resources ---
class ExamResourcesPage extends StatefulWidget {
  const ExamResourcesPage({super.key});

  @override
  State<ExamResourcesPage> createState() => _ExamResourcesPageState();
}

class _ExamResourcesPageState extends State<ExamResourcesPage> {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  List<Map<String, dynamic>> _resources = [];
  bool _isLoading = true;
  String _selectedCategory = 'அனைத்தும்';

  @override
  void initState() {
    super.initState();
    _loadResources();
  }

  // Fetches exam resources from Firebase Realtime Database
  void _loadResources() async {
    setState(() => _isLoading = true);
    
    try {
      final snapshot = await _database.child('exam_resources').get();
      
      if (snapshot.exists && snapshot.value != null) {
        // Ensure data is treated as a Map of String to dynamic
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        List<Map<String, dynamic>> loadedResources = [];
        
        data.forEach((key, value) {
          // Each value is a Map representing a resource
          final resource = Map<String, dynamic>.from(value as Map);
          resource['id'] = key; // Add the unique push ID as 'id' field
          loadedResources.add(resource);
        });
        
        // Sort resources by timestamp, newest first
        loadedResources.sort((a, b) => 
          (b['timestamp'] ?? 0).compareTo(a['timestamp'] ?? 0)
        );
        
        setState(() {
          _resources = loadedResources;
        });
      }
    } catch (e) {
      // Show an error message if loading fails
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('வளங்களை ஏற்றுவதில் பிழை: $e')),
      );
    } finally {
      setState(() => _isLoading = false); // Stop loading indicator
    }
  }

  // Filters resources based on the selected category
  List<Map<String, dynamic>> get _filteredResources {
    if (_selectedCategory == 'அனைத்தும்') {
      return _resources;
    }
    return _resources.where((resource) => 
      resource['category'] == _selectedCategory
    ).toList();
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
            if (_isLoading)
              SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(BlueTheme.lightBlue),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    FadeInUp(
                      duration: const Duration(milliseconds: 600),
                      child: _buildStatsCard(),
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
                      child: _buildResourcesList(),
                    ),
                  ]),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FadeInUp(
        delay: const Duration(milliseconds: 600),
        child: FloatingActionButton.extended(
          onPressed: () async {
            // Navigate to AddResourcePage and refresh resources if new one was added
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddResourcePage(),
              ),
            );
            if (result == true) { // If a resource was successfully added
              _loadResources();
            }
          },
          backgroundColor: BlueTheme.lightBlue,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'புதிய வளம் சேர்க்க',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // App bar for the Exam Resources Page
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
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [BlueTheme.gradientStart, BlueTheme.gradientEnd],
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
            "தேர்வு வளங்கள்",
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

  // Card displaying overall statistics (total resources, categories)
  Widget _buildStatsCard() {
    final totalResources = _resources.length;
    final categories = _resources.map((r) => r['category']).toSet().length;
    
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
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [BlueTheme.lightBlue, BlueTheme.primaryBlue],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.folder_special, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'மொத்த வளங்கள்',
                  style: TextStyle(
                    fontSize: 14,
                    color: BlueTheme.darkBlue.withOpacity(0.7),
                  ),
                ),
                Text(
                  '$totalResources வளங்கள்',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.darkBlue,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Icon(Icons.category, color: Colors.green, size: 24),
                const SizedBox(height: 4),
                Text(
                  '$categories பிரிவுகள்',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Horizontal list of filter chips for categories
  Widget _buildCategoryFilter() {
    // Collect all unique categories and add 'அனைத்தும்' (All)
    final categories = ['அனைத்தும்', ...(_resources.map((r) => r['category'] as String).toSet().toList())];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'பிரிவுகள்',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: BlueTheme.darkBlue,
          ),
        ),
        const SizedBox(height: 12),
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
                    setState(() => _selectedCategory = category);
                  },
                  backgroundColor: Colors.white,
                  selectedColor: BlueTheme.lightBlue,
                  checkmarkColor: Colors.white,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // List of filtered resources
  Widget _buildResourcesList() {
    if (_filteredResources.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Icon(Icons.folder_open, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'வளங்கள் இல்லை',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: BlueTheme.darkBlue,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'புதிய வளங்களைச் சேர்க்க கீழே உள்ள பட்டனை அழுத்தவும்',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: BlueTheme.darkBlue.withOpacity(0.6),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'வளங்கள் பட்டியல்',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: BlueTheme.darkBlue,
          ),
        ),
        const SizedBox(height: 12),
        // Iterate through filtered resources and build a card for each
        ..._filteredResources.asMap().entries.map((entry) {
          final index = entry.key;
          final resource = entry.value;
          return FadeInUp(
            delay: Duration(milliseconds: 100 * index),
            duration: const Duration(milliseconds: 600),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildResourceCard(resource),
            ),
          );
        }).toList(),
      ],
    );
  }

  // Widget to display a single resource as a card
  Widget _buildResourceCard(Map<String, dynamic> resource) {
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
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showResourceDetails(resource), // Show details on tap
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resource['examName'] ?? 'பெயர் இல்லை',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: BlueTheme.darkBlue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.category,
                            size: 14,
                            color: BlueTheme.darkBlue.withOpacity(0.6),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            resource['category'] ?? 'பிரிவு இல்லை',
                            style: TextStyle(
                              fontSize: 12,
                              color: BlueTheme.darkBlue.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.person,
                            size: 14,
                            color: BlueTheme.darkBlue.withOpacity(0.6),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            resource['uploaderName'] ?? 'அறியப்படாதவர்',
                            style: TextStyle(
                              fontSize: 11,
                              color: BlueTheme.darkBlue.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: BlueTheme.darkBlue.withOpacity(0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Shows a modal bottom sheet with detailed information about a resource
  void _showResourceDetails(Map<String, dynamic> resource) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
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
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.picture_as_pdf,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                resource['examName'] ?? 'பெயர் இல்லை',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: BlueTheme.darkBlue,
                                ),
                              ),
                              Text(
                                resource['category'] ?? 'பிரிவு இல்லை',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: BlueTheme.darkBlue.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (resource['description'] != null && 
                        (resource['description'] as String).isNotEmpty) ...[
                      Text(
                        'விளக்கம்',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: BlueTheme.darkBlue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        resource['description'],
                        style: TextStyle(
                          fontSize: 14,
                          color: BlueTheme.darkBlue.withOpacity(0.8),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          _buildInfoRow(Icons.person, 'பதிவேற்றியவர்', 
                            resource['uploaderName'] ?? 'அறியப்படாதவர்'),
                          const Divider(height: 24),
                          _buildInfoRow(Icons.calendar_today, 'பதிவேற்றப்பட்ட தேதி', 
                            _formatDate(resource['timestamp'])),
                          const Divider(height: 24),
                          _buildInfoRow(Icons.file_present, 'கோப்பு வகை', 'PDF'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context); // Close the bottom sheet first
                          // Navigate to the PDF viewer page
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PdfViewerPage(
                                pdfUrl: resource['pdfUrl'],
                                title: resource['examName'] ?? 'PDF பார்வையாளர்',
                                fileName: resource['fileName'] ?? 'document.pdf',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                        label: const Text(
                          'PDF காண்க',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BlueTheme.lightBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context); // Close the bottom sheet first
                          // Download the PDF
                          _downloadPDF(
                            resource['pdfUrl'],
                            resource['fileName'] ?? 'document.pdf',
                          );
                        },
                        icon: const Icon(Icons.download, color: Colors.white),
                        label: const Text(
                          'PDF பதிவிறக்கம்',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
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

  // Helper widget to build a row for resource details
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: BlueTheme.lightBlue, size: 20),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: BlueTheme.darkBlue.withOpacity(0.7),
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: BlueTheme.darkBlue,
          ),
        ),
      ],
    );
  }

  // Helper function to format timestamp into a readable date string
  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'தெரியவில்லை';
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return '${date.day}/${date.month}/${date.year}';
  }

  // Download PDF function
  Future<void> _downloadPDF(String url, String fileName) async {
    try {
      // Request storage permission
      var status = await Permission.storage.request();
      if (!status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('சேமிப்பக அனுமதி தேவை'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Show download progress dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(BlueTheme.lightBlue),
              ),
              const SizedBox(height: 16),
              const Text('PDF பதிவிறக்கம் நடைபெறுகிறது...'),
            ],
          ),
        ),
      );

      // Get the directory to save the file
      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      // Create the directory if it doesn't exist
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      // Download the file
      final response = await http.get(Uri.parse(url));
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      // Close the progress dialog
      Navigator.pop(context);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PDF வெற்றிகரமாக பதிவிறக்கப்பட்டது: $filePath'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      // Close the progress dialog if it's open
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('பதிவிறக்கத்தில் பிழை: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

// --- Add Resource Page - Upload new exam resources ---
class AddResourcePage extends StatefulWidget {
  const AddResourcePage({super.key});

  @override
  State<AddResourcePage> createState() => _AddResourcePageState();
}

class _AddResourcePageState extends State<AddResourcePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _examNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  
  String _selectedCategory = 'TNPSC'; // Default category
  File? _selectedFile;
  String? _selectedFileName;
  bool _isUploading = false;

  // Predefined list of categories for the dropdown
  final List<String> _categories = [
    'TNPSC',
    'UPSC',
    'TET',
    'வங்கித் தேர்வுகள்',
    'ரயில்வே',
    'SSC',
    'பொறியியல்',
    'மருத்துவம்',
    'சட்டம்',
    'பள்ளி தேர்வுகள்',
  ];

  // Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  @override
  void dispose() {
    _examNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Function to pick a PDF file from the device
  Future<void> _pickPDFFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'], // Only allow PDF files
      );

      if (result != null) {
        setState(() {
          _selectedFile = File(result.files.single.path!);
          _selectedFileName = result.files.single.name;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('கோப்பு தேர்ந்தெடுக்கப்பட்டது: $_selectedFileName'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('கோப்பு தேர்வில் பிழை: $e')),
      );
    }
  }

  // Function to upload the selected resource to Firebase Storage and Realtime Database
  Future<void> _uploadResource() async {
    // Validate form fields
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Check if a file has been selected
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF கோப்பைத் தேர்ந்தெடுக்கவும்!')),
      );
      return;
    }

    // Check if a user is logged in
    User? currentUser = _auth.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('நீங்கள் உள்நுழைந்திருக்க வேண்டும்!')),
      );
      return;
    }

    setState(() => _isUploading = true); // Start uploading indicator

    try {
      // 1. Upload file to Firebase Storage
      // IMPORTANT: The Firebase Cloud Storage Security Rules MUST allow this write operation.
      // Make sure your Storage Rules permit authenticated users to write to
      // 'exam_resources/{user_id}/{file_name}'.
      String storagePath = 'exam_resources/${currentUser.uid}/${DateTime.now().millisecondsSinceEpoch}_$_selectedFileName';
      Reference storageRef = _storage.ref().child(storagePath);
      
      UploadTask uploadTask = storageRef.putFile(_selectedFile!);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL(); // Get public download URL

      // 2. Save resource metadata to Firebase Realtime Database
      // Get a reference to the 'exam_resources' node and generate a unique key
      DatabaseReference newResourceRef = _database.child('exam_resources').push();
      await newResourceRef.set({
        'examName': _examNameController.text.trim(),           // Stores the exam name (String)
        'description': _descriptionController.text.trim(),     // Stores the description (String)
        'category': _selectedCategory,                         // Stores the selected category (String)
        'pdfUrl': downloadUrl,                                 // Stores the Storage download URL (String)
        'fileName': _selectedFileName,                         // Stores the original file name (String)
        'uploaderId': currentUser.uid,                         // Stores the uploader's User ID (String)
        'uploaderName': currentUser.displayName ?? 'அறியப்படாதவர்', // Stores uploader's name (String)
        'uploaderEmail': currentUser.email,                    // Stores uploader's email (String)
        'timestamp': ServerValue.timestamp,                    // Stores server-generated timestamp (Number/Long)
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('வளம் வெற்றிகரமாகப் பதிவேற்றப்பட்டது!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true); // Pop with 'true' to indicate successful upload
    } on FirebaseException catch (e) {
      // Handle Firebase-specific errors (like permission denied from Storage)
      // The error message from Firebase often provides good clues.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('பதிவேற்றத்தில் பிழை: ${e.message}')),
      );
    } catch (e) {
      // Handle other potential errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('பதிவேற்றத்தில் பிழை: $e')),
      );
    } finally {
      setState(() => _isUploading = false); // Stop uploading indicator
    }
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
                    child: _buildUploadForm(),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // App bar for the Add Resource Page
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
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [BlueTheme.gradientStart, BlueTheme.gradientEnd],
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
            "புதிய வளம் சேர்க்க",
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

  // Form for uploading a new resource
  Widget _buildUploadForm() {
    return Container(
      padding: const EdgeInsets.all(24),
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
      child: Form(
        key: _formKey,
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
                  child: const Icon(Icons.upload_file, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'தேர்வு வளங்களைப் பதிவேற்றவும்',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: BlueTheme.darkBlue,
                        ),
                      ),
                      Text(
                        'PDF கோப்புகளை மட்டும் பதிவேற்றவும்',
                        style: TextStyle(
                          fontSize: 12,
                          color: BlueTheme.darkBlue.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            Text(
              'தேர்வு பெயர்',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: BlueTheme.darkBlue,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _examNameController,
              decoration: InputDecoration(
                hintText: 'எ.கா: TNPSC Group 2 - 2024',
                prefixIcon: Icon(Icons.title, color: BlueTheme.lightBlue),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: BlueTheme.accentBlue.withOpacity(0.2),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: BlueTheme.lightBlue,
                    width: 2,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'தேர்வு பெயரை உள்ளிடவும்';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            
            Text(
              'பிரிவு',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: BlueTheme.darkBlue,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: BlueTheme.accentBlue.withOpacity(0.2),
                ),
              ),
              child: DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.category, color: BlueTheme.lightBlue),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(16),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
            ),
            const SizedBox(height: 24),
            
            Text(
              'விளக்கம் (விரும்பினால்)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: BlueTheme.darkBlue,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'இந்த வளத்தைப் பற்றிய சிறு விளக்கம்...',
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(bottom: 60),
                  child: Icon(Icons.description, color: BlueTheme.lightBlue),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: BlueTheme.accentBlue.withOpacity(0.2),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: BlueTheme.lightBlue,
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            Text(
              'PDF கோப்பு',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: BlueTheme.darkBlue,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _isUploading ? null : _pickPDFFile,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _selectedFile != null 
                        ? Colors.green 
                        : BlueTheme.accentBlue.withOpacity(0.2),
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _selectedFile != null ? Icons.check_circle : Icons.upload_file,
                      size: 48,
                      color: _selectedFile != null ? Colors.green : BlueTheme.lightBlue,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _selectedFile != null 
                          ? _selectedFileName! 
                          : 'PDF கோப்பைத் தேர்ந்தெடுக்க கிளிக் செய்க',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: _selectedFile != null ? FontWeight.bold : FontWeight.normal,
                        color: _selectedFile != null 
                            ? Colors.green 
                            : BlueTheme.darkBlue.withOpacity(0.7),
                      ),
                    ),
                    if (_selectedFile != null) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _selectedFile = null;
                            _selectedFileName = null;
                          });
                        },
                        icon: const Icon(Icons.close, size: 16),
                        label: const Text('நீக்கு'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _uploadResource, // Disable button if uploading
                style: ElevatedButton.styleFrom(
                  backgroundColor: BlueTheme.lightBlue,
                  disabledBackgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                ),
                child: _isUploading
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                BlueTheme.darkBlue, // Use dark blue for contrast
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'பதிவேற்றம் நடைபெறுகிறது...',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54, // Readable color on grey background
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.cloud_upload, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'வளத்தைப் பதிவேற்றவும்',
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
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.blue.shade200,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'PDF கோப்புகள் மட்டும் ஏற்றுக்கொள்ளப்படும். அதிகபட்ச கோப்பு அளவு: 10MB',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- PDF Viewer Page ---
class PdfViewerPage extends StatefulWidget {
  final String pdfUrl;
  final String title;
  final String fileName;

  const PdfViewerPage({
    super.key, 
    required this.pdfUrl, 
    required this.title,
    required this.fileName,
  });

  @override
  State<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    // Simulate loading completion after a delay
    // In a real app, you would use a proper loading mechanism
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  // Download PDF function
  Future<void> _downloadPDF() async {
    setState(() => _isDownloading = true);
    
    try {
      // Request storage permission
      var status = await Permission.storage.request();
      if (!status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('சேமிப்பக அனுமதி தேவை'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isDownloading = false);
        return;
      }

      // Get the directory to save the file
      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      // Create the directory if it doesn't exist
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      // Download the file
      final response = await http.get(Uri.parse(widget.pdfUrl));
      final filePath = '${directory.path}/${widget.fileName}';
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      setState(() => _isDownloading = false);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PDF வெற்றிகரமாக பதிவிறக்கப்பட்டது: $filePath'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      setState(() => _isDownloading = false);
      
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('பதிவிறக்கத்தில் பிழை: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: BlueTheme.primaryBlue,
        foregroundColor: Colors.white,
        actions: [
          if (!_hasError)
            IconButton(
              icon: _isDownloading 
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.download),
              onPressed: _isDownloading ? null : _downloadPDF,
              tooltip: 'PDF பதிவிறக்கம்',
            ),
        ],
      ),
      body: Stack(
        children: [
          // PDF Viewer
          if (!_hasError)
            PdfViewer.uri(
              Uri.parse(widget.pdfUrl),
              params: PdfViewerParams(
                // You can customize the PDF viewer here
                minScale: 1.0,
                maxScale: 5.0,
                panEnabled: true,
              ),
            ),
          
          // Loading indicator
          if (_isLoading && !_hasError)
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(BlueTheme.lightBlue),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'PDF ஏற்றப்படுகிறது...',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: BlueTheme.darkBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          
          // Error message
          if (_hasError)
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.red.shade700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _isLoading = true;
                          _hasError = false;
                          _errorMessage = '';
                        });
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('மீண்டும் முயற்சி செய்ய'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BlueTheme.lightBlue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}