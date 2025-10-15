import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart'; // Import file_picker package
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart'; // Import Firebase Storage
import 'package:firebase_database/firebase_database.dart'; // Import Firebase Realtime Database
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth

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

class IllakkiyamNotesPage extends StatefulWidget {
  const IllakkiyamNotesPage({super.key});

  @override
  State<IllakkiyamNotesPage> createState() => _IllakkiyamNotesPageState();
}

class _IllakkiyamNotesPageState extends State<IllakkiyamNotesPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();

  File? _documentFile;
  File? _thumbnailFile;
  String _selectedCategory = 'இலக்கணம்';

  final ImagePicker _imagePicker = ImagePicker();
  bool _isLoading = false; // Added for loading state

  // Firebase instances
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<String> _categories = [
    'இலக்கணம்',
    'இலக்கியம்',
    'கவிதை',
    'வரலாறு',
    'நாடகம்',
    'கட்டுரை',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  // Function to upload files to Firebase Storage
  Future<String?> _uploadFile(File file, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask.whenComplete(() {});
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print("Error uploading file: $e");
      _showSnackBar('கோப்பு பதிவேற்றத் தவறிவிட்டது.', isError: true);
      return null;
    }
  }

  // Function to upload the note details to Realtime Database
  Future<void> _uploadNote() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_documentFile == null) {
      _showSnackBar('தயவுசெய்து ஒரு ஆவணத்தைத் தேர்ந்தெடுக்கவும்.', isError: true);
      return;
    }
    if (_thumbnailFile == null) {
      _showSnackBar('தயவுசெய்து ஒரு சிறுபடத்தைத் தேர்ந்தெடுக்கவும்.', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = _auth.currentUser;
      if (user == null) {
        _showSnackBar('பதிவு செய்யப்பட்ட பயனர்கள் மட்டுமே குறிப்புகளைப் பதிவேற்ற முடியும்.', isError: true);
        return;
      }

      // 1. Upload document file to Firebase Storage
      final documentFileName = _documentFile!.path.split('/').last;
      final documentPath = 'illakkiyam_notes/documents/${user.uid}/${DateTime.now().millisecondsSinceEpoch}_$documentFileName';
      final documentUrl = await _uploadFile(_documentFile!, documentPath);
      if (documentUrl == null) {
        return; // Exit if document upload failed
      }

      // 2. Upload thumbnail file to Firebase Storage
      final thumbnailFileName = _thumbnailFile!.path.split('/').last;
      final thumbnailPath = 'illakkiyam_notes/thumbnails/${user.uid}/${DateTime.now().millisecondsSinceEpoch}_$thumbnailFileName';
      final thumbnailUrl = await _uploadFile(_thumbnailFile!, thumbnailPath);
      if (thumbnailUrl == null) {
        return; // Exit if thumbnail upload failed
      }

      // 3. Save note details to Realtime Database
      final newNoteRef = _database.ref().child('illakkiyam_notes').push(); // Creates a unique ID
      await newNoteRef.set({
        'id': newNoteRef.key, // Store the generated key as id
        'title': _titleController.text.trim(),
        'author': _authorController.text.trim(),
        'category': _selectedCategory,
        'documentUrl': documentUrl,
        'documentFileName': documentFileName,
        'thumbnailUrl': thumbnailUrl,
        'timestamp': ServerValue.timestamp, // Firebase server-side timestamp
        'uploadedBy': user.uid,
      });

      _showSnackBar('ஆவணம் வெற்றிகரமாக பதிவேற்றப்பட்டது!', isError: false);
      _resetForm(); // Reset form after successful upload
      // Optionally navigate back or to another page
      Navigator.pop(context);

    } catch (e) {
      print("Error uploading note: $e");
      _showSnackBar('ஆவணம் பதிவேற்றத் தவறிவிட்டது: $e', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _titleController.clear();
    _authorController.clear();
    setState(() {
      _documentFile = null;
      _thumbnailFile = null;
      _selectedCategory = 'இலக்கணம்';
    });
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating, // Make it floating for better visibility
      ),
    );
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
                    child: _buildFormCard(),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: FadeInUp(
        delay: const Duration(milliseconds: 800),
        duration: const Duration(milliseconds: 600),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _uploadNote, // Disable button when loading
              style: ElevatedButton.styleFrom(
                backgroundColor: BlueTheme.lightBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white) // Show loading indicator
                  : const Text(
                      'பதிவேற்று',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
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
            color: BlueTheme.accentBlue.withOpacity(0.2), // Used theme color for consistency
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
            "இலக்கியக் குறிப்புகள்",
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

  Widget _buildFormCard() {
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
            Text(
              'ஆவணத் தகவல்கள்',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: BlueTheme.darkBlue,
              ),
            ),
            const SizedBox(height: 20),
            _buildTitleField(),
            const SizedBox(height: 20),
            _buildAuthorField(),
            const SizedBox(height: 20),
            _buildCategoryDropdown(),
            const SizedBox(height: 20),
            _buildDocumentUpload(),
            const SizedBox(height: 20),
            _buildThumbnailUpload(),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ஆவணத்தின் பெயர்',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: BlueTheme.darkBlue,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _titleController,
          decoration: InputDecoration(
            hintText: 'ஆவணத்தின் பெயரை உள்ளிடவும்',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: BlueTheme.accentBlue.withOpacity(0.3),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: BlueTheme.accentBlue.withOpacity(0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: BlueTheme.lightBlue,
                width: 2,
              ),
            ),
            prefixIcon: Icon(
              Icons.title,
              color: BlueTheme.lightBlue,
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'ஆவணத்தின் பெயரை உள்ளிடவும்';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildAuthorField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ஆசிரியர் பெயர்',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: BlueTheme.darkBlue,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _authorController,
          decoration: InputDecoration(
            hintText: 'ஆசிரியரின் பெயரை உள்ளிடவும்',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: BlueTheme.accentBlue.withOpacity(0.3),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: BlueTheme.accentBlue.withOpacity(0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: BlueTheme.lightBlue,
                width: 2,
              ),
            ),
            prefixIcon: Icon(
              Icons.person,
              color: BlueTheme.lightBlue,
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'ஆசிரியரின் பெயரை உள்ளிடவும்';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'பிரிவு',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: BlueTheme.darkBlue,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: BlueTheme.accentBlue.withOpacity(0.3),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCategory,
              isExpanded: true,
              icon: Icon(
                Icons.arrow_drop_down,
                color: BlueTheme.lightBlue,
              ),
              items: _categories.map((String category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedCategory = newValue!;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentUpload() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ஆவணம் பதிவேற்றம்',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: BlueTheme.darkBlue,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            // Use file_picker package to pick any file type
            FilePickerResult? result = await FilePicker.platform.pickFiles(
              type: FileType.custom,
              allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'ppt', 'pptx'],
            );
            
            if (result != null) {
              setState(() {
                _documentFile = File(result.files.single.path!);
              });
            }
          },
          child: Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: BlueTheme.accentBlue.withOpacity(0.3),
              ),
            ),
            child: _documentFile != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.description,
                          color: BlueTheme.lightBlue,
                          size: 40,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _documentFile!.path.split('/').last,
                          style: TextStyle(
                            fontSize: 14,
                            color: BlueTheme.darkBlue,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_upload,
                          color: BlueTheme.lightBlue,
                          size: 40,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'ஆவணத்தைத் தேர்ந்தெடுக்கவும்',
                          style: TextStyle(
                            fontSize: 14,
                            color: BlueTheme.darkBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildThumbnailUpload() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'சிறுபடம் பதிவேற்றம்',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: BlueTheme.darkBlue,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final XFile? pickedFile = await _imagePicker.pickImage(
              source: ImageSource.gallery,
            );
            if (pickedFile != null) {
              setState(() {
                _thumbnailFile = File(pickedFile.path);
              });
            }
          },
          child: Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: BlueTheme.accentBlue.withOpacity(0.3),
              ),
            ),
            child: _thumbnailFile != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      _thumbnailFile!,
                      fit: BoxFit.cover,
                    ),
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.image,
                          color: BlueTheme.lightBlue,
                          size: 40,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'சிறுபடத்தைத் தேர்ந்தெடுக்கவும்',
                          style: TextStyle(
                            fontSize: 14,
                            color: BlueTheme.darkBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}