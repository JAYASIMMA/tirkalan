import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_core/firebase_core.dart'; // Ensure Firebase is initialized
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Added for FirebaseAuth
import 'package:firebase_storage/firebase_storage.dart'; // Keep for consistency, though not used in YouTube specific upload
import 'package:image_picker/image_picker.dart'; // Keep for consistency, though not used in YouTube specific upload
import 'package:file_picker/file_picker.dart'; // Keep for consistency, though not used in YouTube specific upload
import 'dart:io';
import 'dart:async';

// Using the same BlueTheme from ProfileSettingsPage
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

class YoutubeVideoUploadPage extends StatefulWidget {
  const YoutubeVideoUploadPage({super.key});

  @override
  State<YoutubeVideoUploadPage> createState() => _YoutubeVideoUploadPageState();
}

class _YoutubeVideoUploadPageState extends State<YoutubeVideoUploadPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController(text: "0:00"); // Default or placeholder duration
  final _youtubeLinkController = TextEditingController(); // New controller for the YouTube link

  String _selectedCategory = 'general';
  bool _isSaving = false; // Changed from _isUploading for clarity with YouTube links

  // Categories in Tamil
  final Map<String, String> _categories = {
    'general': 'பொது',
    'herbs': 'மூலிகைகள்',
    'diet': 'உணவு',
    'remedies': 'மருத்துவம்',
    'yoga': 'யோகா',
    'meditation': 'தியானம்',
  };

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _youtubeLinkController.dispose();
    super.dispose();
  }

  // Helper function to extract YouTube video ID and create thumbnail URL
  String? _getYoutubeVideoId(String url) {
    RegExp regExp = RegExp(
      r".*(?:youtu.be\/|v\/|u\/\w\/|embed\/|watch\?v=|\&v=)([^#\&\?]*).*",
      caseSensitive: false,
      multiLine: false,
    );
    if (regExp.hasMatch(url)) {
      return regExp.firstMatch(url)?.group(1);
    }
    return null;
  }

  Future<void> _saveYoutubeVideo() async {
    if (!_formKey.currentState!.validate() || _youtubeLinkController.text.trim().isEmpty) {
      _showSnackBar('அனைத்து புலங்களையும் நிரப்பவும் மற்றும் YouTube இணைப்பை உள்ளிடவும்', Colors.red);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        _showSnackBar('வீடியோவைப் பதிவேற்ற உள்நுழைய வேண்டும்', Colors.red);
        setState(() {
          _isSaving = false;
        });
        return;
      }

      final String videoId = DateTime.now().millisecondsSinceEpoch.toString();
      final String? youtubeVideoId = _getYoutubeVideoId(_youtubeLinkController.text.trim());
      
      // Generate standard YouTube thumbnail URL
      final String thumbnailUrl = (youtubeVideoId != null)
          ? 'https://img.youtube.com/vi/$youtubeVideoId/mqdefault.jpg' // Medium quality default thumbnail
          : 'https://via.placeholder.com/1280x720.png?text=No+Thumbnail'; // Fallback placeholder image

      // Prepare multi-language labels and captions.
      // For now, using Tamil inputs for English as well.
      final String tamilTitle = _titleController.text.trim();
      final String tamilDescription = _descriptionController.text.trim();

      // Save metadata to Firestore
      await FirebaseFirestore.instance.collection('videos').doc(videoId).set({
        'id': videoId,
        'title': tamilTitle,
        'description': tamilDescription,
        'videoUrl': _youtubeLinkController.text.trim(), // Save the exact YouTube link
        'thumbnailUrl': thumbnailUrl,
        'duration': _durationController.text.trim(),
        'category': _selectedCategory,
        'views': 0, // Storing as an integer number, as per your schema
        'uploadDate': FieldValue.serverTimestamp(), // Firestore's server timestamp
        'isYoutubeVideo': true, // Flag to identify YouTube videos
        'labels': {
          'tamil': tamilTitle,
          'english': tamilTitle, // Placeholder for English, ideally separate input
          // Add other languages here if you have inputs for them
        },
        'captions': {
          'tamil': tamilDescription,
          'english': tamilDescription, // Placeholder for English, ideally separate input
          // Add other languages here if you have inputs for them
        },
        'tags': [], // Initial empty array for tags, to be populated later
        'isActive': true, // Defaulting to true as per your schema
        'uploadedBy': currentUser.uid, // User ID of the uploader
        'lastModified': FieldValue.serverTimestamp(), // Timestamp for last modification
      });

      _showSnackBar('YouTube வீடியோ வெற்றிகரமாக சேமிக்கப்பட்டது!', Colors.green);
      Navigator.of(context).pop();
    } catch (e) {
      _showSnackBar('சேமிப்பதில் பிழை: $e', Colors.red);
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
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
            SliverAppBar(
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
              centerTitle: true,
              title: FadeInDown(
                duration: const Duration(milliseconds: 600),
                child: const Text(
                  "YouTube வீடியோ பதிவேற்றம்",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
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
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  FadeInUp(
                    duration: const Duration(milliseconds: 600),
                    child: _buildYoutubeLinkSection(), // Section for the YouTube link
                  ),
                  const SizedBox(height: 24),
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    duration: const Duration(milliseconds: 600),
                    child: _buildVideoDetailsSection(),
                  ),
                  const SizedBox(height: 24),
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    duration: const Duration(milliseconds: 600),
                    child: _buildSaveButton(), // Save button
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildYoutubeLinkSection() {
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: BlueTheme.lightBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.link, color: BlueTheme.primaryBlue),
              ),
              const SizedBox(width: 12),
              const Text(
                'YouTube இணைப்பு',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: BlueTheme.darkBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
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
            child: TextFormField(
              controller: _youtubeLinkController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'தயவுசெய்து YouTube இணைப்பை உள்ளிடவும்';
                }
                // Basic URL validation, can be enhanced
                if (!Uri.tryParse(value)!.hasAbsolutePath ?? true) {
                  return 'சரியான YouTube இணைப்பை உள்ளிடவும்';
                }
                return null;
              },
              decoration: InputDecoration(
                labelText: 'YouTube வீடியோ இணைப்பு',
                labelStyle: TextStyle(color: BlueTheme.darkBlue),
                prefixIcon: const Icon(Icons.link, color: BlueTheme.lightBlue),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoDetailsSection() {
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
      child: Form(
        key: _formKey, // Using the same form key for validation
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: BlueTheme.lightBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.info, color: BlueTheme.primaryBlue),
                ),
                const SizedBox(width: 12),
                const Text(
                  'வீடியோ விவரங்கள்',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.darkBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _titleController,
              label: 'தலைப்பு (தமிழில்)',
              icon: Icons.title,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'தயவுசெய்து ஒரு தலைப்பை உள்ளிடவும்';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _descriptionController,
              label: 'விளக்கம் (தமிழில்)',
              icon: Icons.description,
              maxLines: 3,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'தயவுசெய்து ஒரு விளக்கத்தை உள்ளிடவும்';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildCategorySelector(),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _durationController,
              label: 'காலம் (நிமிடங்கள்:விநாடிகள்)',
              icon: Icons.timer,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'தயவுசெய்து காலத்தை உள்ளிடவும்';
                }
                // Basic duration format validation (MM:SS)
                if (!RegExp(r'^\d{1,2}:\d{2}$').hasMatch(value)) {
                  return 'சரியான வடிவத்தை உள்ளிடவும் (MM:SS)';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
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
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: BlueTheme.darkBlue),
          prefixIcon: Icon(icon, color: BlueTheme.lightBlue),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Container(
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: BlueTheme.lightBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.category, color: BlueTheme.lightBlue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'வகை',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: BlueTheme.darkBlue,
                  ),
                ),
                Text(
                  'வீடியோ வகையைத் தேர்ந்தெடுக்கவும்',
                  style: TextStyle(
                    fontSize: 12,
                    color: BlueTheme.darkBlue.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          DropdownButton<String>(
            value: _selectedCategory,
            underline: const SizedBox(),
            items: _categories.entries.map((entry) {
              return DropdownMenuItem<String>(
                value: entry.key,
                child: Text(entry.value),
              );
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() => _selectedCategory = newValue);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [BlueTheme.gradientStart, BlueTheme.gradientEnd],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _isSaving ? null : _saveYoutubeVideo,
          child: Center(
            child: _isSaving
                ? const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  )
                : const Text(
                    'YouTube வீடியோவை சேமிக்கவும்',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}