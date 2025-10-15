import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <--- ADD THIS IMPORT
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'youtube_video.dart'; // Make sure this path is correct if you have it in a separate file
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

class VideoUploadPage extends StatefulWidget {
  const VideoUploadPage({super.key});

  @override
  State<VideoUploadPage> createState() => _VideoUploadPageState();
}

class _VideoUploadPageState extends State<VideoUploadPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController(text: "0:00");
  
  File? _videoFile;
  File? _thumbnailFile;
  String _selectedCategory = 'general';
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  
  final ImagePicker _imagePicker = ImagePicker();
  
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
    super.dispose();
  }

  Future<void> _pickVideo() async {
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );
      
      if (result != null && result.files.single.path != null) {
        setState(() {
          _videoFile = File(result.files.single.path!);
        });
        
        // Get video duration
        // For a real app, integrate a package like video_player or flutter_video_info
        _getVideoDuration(_videoFile!);
      }
    } catch (e) {
      _showSnackBar('வீடியோவைத் தேர்ந்தெடுப்பதில் பிழை: $e', Colors.red);
    }
  }

  Future<void> _getVideoDuration(File videoFile) async {
    // This is a simplified implementation. In a real app, you would use a package
    // like `video_player` or `flutter_video_info` to get the actual duration.
    // Example using a placeholder:
    // This could be updated later with actual duration extraction.
    setState(() {
      _durationController.text = "05:30"; // Default duration placeholder for display
    });

    // To get actual duration, you might do something like:
    /*
    try {
      VideoPlayerController controller = VideoPlayerController.file(videoFile);
      await controller.initialize();
      Duration videoDuration = controller.value.duration;
      String formattedDuration = "${videoDuration.inMinutes.remainder(60).toString().padLeft(2, '0')}:"
                                 "${videoDuration.inSeconds.remainder(60).toString().padLeft(2, '0')}";
      setState(() {
        _durationController.text = formattedDuration;
      });
      await controller.dispose();
    } catch (e) {
      print("Error getting video duration: $e");
      setState(() {
        _durationController.text = "00:00"; // Fallback
      });
    }
    */
  }


  Future<void> _pickThumbnail() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      
      if (image != null) {
        setState(() {
          _thumbnailFile = File(image.path);
        });
      }
    } catch (e) {
      _showSnackBar('சிறுபடத்தைத் தேர்ந்தெடுப்பதில் பிழை: $e', Colors.red);
    }
  }

  Future<void> _uploadVideo() async {
    if (!_formKey.currentState!.validate() || _videoFile == null || _thumbnailFile == null) {
      _showSnackBar('அனைத்து புலங்களையும் நிரப்பவும் மற்றும் வீடியோ மற்றும் சிறுபடத்தைத் தேர்ந்தெடுக்கவும்', Colors.red);
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    try {
      final User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        _showSnackBar('வீடியோவைப் பதிவேற்ற உள்நுழைய வேண்டும்', Colors.red);
        setState(() {
          _isUploading = false;
        });
        return;
      }

      // Generate unique IDs
      final String videoId = DateTime.now().millisecondsSinceEpoch.toString();
      final Reference videoRef = FirebaseStorage.instance.ref().child('uploaded_videos/$videoId.mp4'); // Changed storage path
      final Reference thumbnailRef = FirebaseStorage.instance.ref().child('uploaded_thumbnails/$videoId.jpg'); // Changed storage path

      // Upload video
      final UploadTask videoUploadTask = videoRef.putFile(_videoFile!);
      videoUploadTask.snapshotEvents.listen((event) {
        setState(() {
          _uploadProgress = (event.bytesTransferred / event.totalBytes) * 50; // 50% for video
        });
      });

      final TaskSnapshot videoSnapshot = await videoUploadTask;
      final String videoUrl = await videoSnapshot.ref.getDownloadURL();

      // Upload thumbnail
      final UploadTask thumbnailUploadTask = thumbnailRef.putFile(_thumbnailFile!);
      thumbnailUploadTask.snapshotEvents.listen((event) {
        setState(() {
          _uploadProgress = 50 + (event.bytesTransferred / event.totalBytes) * 50; // 50% for thumbnail
        });
      });

      final TaskSnapshot thumbnailSnapshot = await thumbnailUploadTask;
      final String thumbnailUrl = await thumbnailSnapshot.ref.getDownloadURL();

      // Prepare multi-language labels and captions.
      // Using Tamil inputs for English as well, as UI only provides one language input for now.
      final String tamilTitle = _titleController.text.trim();
      final String tamilDescription = _descriptionController.text.trim();

      // Save metadata to Firestore in the 'uploadedvideos' collection
      await FirebaseFirestore.instance.collection('uploadedvideos').doc(videoId).set({ // <--- COLLECTION CHANGE HERE
        'id': videoId,
        'title': tamilTitle,
        'description': tamilDescription,
        'videoUrl': videoUrl,
        'thumbnailUrl': thumbnailUrl,
        'duration': _durationController.text.trim(),
        'category': _selectedCategory,
        'views': 0, // Storing as an integer number, as per your schema
        'uploadDate': FieldValue.serverTimestamp(), // Firestore's server timestamp
        'isYoutubeVideo': false, // This is a direct upload, so false
        'labels': {
          'tamil': tamilTitle,
          'english': tamilTitle, // Placeholder for English
          // Add other languages here if you have inputs for them
        },
        'captions': {
          'tamil': tamilDescription,
          'english': tamilDescription, // Placeholder for English
          // Add other languages here if you have inputs for them
        },
        'tags': [], // Initial empty array for tags, to be populated later
        'isActive': true, // Defaulting to true as per your schema
        'uploadedBy': currentUser.uid, // User ID of the uploader
        'lastModified': FieldValue.serverTimestamp(), // Timestamp for last modification
      });

      setState(() {
        _isUploading = false;
        _uploadProgress = 0.0;
      });

      _showSnackBar('வீடியோ வெற்றிகரமாக பதிவேற்றப்பட்டது!', Colors.green);
      
      // Navigate back after successful upload
      Navigator.of(context).pop();
    } catch (e) {
      setState(() {
        _isUploading = false;
        _uploadProgress = 0.0;
      });
      _showSnackBar('பதிவேற்றும் போது பிழை: $e', Colors.red);
      // Log the error for debugging
      print("Upload error: $e");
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
                    "வீடியோ பதிவேற்றம்",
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
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  FadeInUp(
                    duration: const Duration(milliseconds: 600),
                    child: _buildVideoSelectionSection(),
                  ),
                  const SizedBox(height: 24),
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    duration: const Duration(milliseconds: 600),
                    child: _buildThumbnailSelectionSection(),
                  ),
                  const SizedBox(height: 24),
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    duration: const Duration(milliseconds: 600),
                    child: _buildVideoDetailsSection(),
                  ),
                  const SizedBox(height: 24),
                  if (_isUploading)
                    FadeInUp(
                      delay: const Duration(milliseconds: 600),
                      duration: const Duration(milliseconds: 600),
                      child: _buildUploadProgressSection(),
                    ),
                  const SizedBox(height: 24),
                  FadeInUp(
                    delay: const Duration(milliseconds: 800),
                    duration: const Duration(milliseconds: 600),
                    child: _buildYoutubeLinkButton(), // NEW BUTTON
                  ),
                  const SizedBox(height: 16),
                  FadeInUp(
                    delay: const Duration(milliseconds: 900),
                    duration: const Duration(milliseconds: 600),
                    child: _buildUploadButton(),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildYoutubeLinkButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white, // Different background to distinguish
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BlueTheme.primaryBlue, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const YoutubeVideoUploadPage()),
            );
          },
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.link, color: BlueTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'YouTube வீடியோவைச் சேர்க்கவும்',
                  style: TextStyle(
                    color: BlueTheme.primaryBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- All other existing methods (_buildVideoSelectionSection, etc.) remain the same ---
  Widget _buildVideoSelectionSection() {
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
                child: const Icon(Icons.video_file, color: BlueTheme.primaryBlue),
              ),
              const SizedBox(width: 12),
              const Text(
                'வீடியோவைத் தேர்ந்தெடுக்கவும்',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: BlueTheme.darkBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_videoFile != null)
            Container(
              height: 120,
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: BlueTheme.cardBlue,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BlueTheme.lightBlue),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.video_library, size: 40, color: BlueTheme.primaryBlue),
                        const SizedBox(height: 8),
                        Text(
                          _videoFile!.path.split('/').last,
                          style: const TextStyle(
                            fontSize: 12,
                            color: BlueTheme.primaryBlue,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => setState(() => _videoFile = null),
                    ),
                  ),
                ],
              ),
            ),
          Container(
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
                onTap: _pickVideo,
                child: const Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.video_library, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'வீடியோவைத் தேர்ந்தெடுக்கவும்',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnailSelectionSection() {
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
                child: const Icon(Icons.image, color: BlueTheme.primaryBlue),
              ),
              const SizedBox(width: 12),
              const Text(
                'சிறுபடத்தைத் தேர்ந்தெடுக்கவும்',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: BlueTheme.darkBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_thumbnailFile != null)
            Container(
              height: 120,
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BlueTheme.lightBlue),
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      _thumbnailFile!,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => setState(() => _thumbnailFile = null),
                    ),
                  ),
                ],
              ),
            ),
          Container(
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
                onTap: _pickThumbnail,
                child: const Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.image, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'சிறுபடத்தைத் தேர்ந்தெடுக்கவும்',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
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
        key: _formKey,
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

  Widget _buildUploadProgressSection() {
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
                child: const Icon(Icons.cloud_upload, color: BlueTheme.primaryBlue),
              ),
              const SizedBox(width: 12),
              Text(
                'பதிவேற்றுகிறது... ${_uploadProgress.toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: BlueTheme.darkBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: _uploadProgress / 100,
            backgroundColor: BlueTheme.cardBlue,
            valueColor: const AlwaysStoppedAnimation<Color>(BlueTheme.primaryBlue),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadButton() {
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
          onTap: _isUploading ? null : _uploadVideo,
          child: Center(
            child: _isUploading
                ? const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  )
                : const Text(
                    'வீடியோவை பதிவேற்று',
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
