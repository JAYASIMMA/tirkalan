// lib/illakkiyam_notes_page.dart (or wherever your class is defined)

import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart'; // For uploader details
import 'package:uuid/uuid.dart'; // For generating unique IDs
import 'package:firebase_messaging/firebase_messaging.dart'; // For push notifications
import 'package:http/http.dart' as http; // For sending notification requests
import 'dart:convert'; // For JSON encoding

// Make sure you have these dependencies in pubspec.yaml:
// uuid: ^latest_version // e.g., ^4.3.0
// firebase_messaging: ^latest_version
// http: ^latest_version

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

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  // IMPORTANT: Replace 'YOUR_FCM_SERVER_KEY' with your actual FCM server key
  // You can find this in your Firebase Console -> Project settings -> Cloud Messaging tab.
  // It's labeled "Server key" (Legacy API key).
  final String _serverKey = 'YOUR_FIREBASE_CLOUD_MESSAGING_SERVER_KEY';

  // Initialize notifications
  Future<void> initialize() async {
    // Request permission for iOS
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
      print('User granted provisional permission');
    } else {
      print('User declined or has not accepted permission');
    }

    // Get the token
    String? token = await _firebaseMessaging.getToken();
    print('FCM Token: $token');

    // Save the token to database
    await _saveTokenToDatabase(token);
  }

  // Save token to database
  Future<void> _saveTokenToDatabase(String? token) async {
    if (token == null) return;

    final FirebaseAuth _auth = FirebaseAuth.instance;
    final User? currentUser = _auth.currentUser;
    
    if (currentUser != null) {
      DatabaseReference tokensRef = FirebaseDatabase.instance.ref('user_tokens/${currentUser.uid}');
      await tokensRef.set({
        'token': token,
        'createdAt': ServerValue.timestamp,
      });
    }
  }

  // Send notification to all users when new resource is added
  Future<void> sendNotificationToAllUsers({
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    try {
      // Get all user tokens from database
      DatabaseReference tokensRef = FirebaseDatabase.instance.ref('user_tokens');
      DataSnapshot snapshot = await tokensRef.get();
      
      if (snapshot.exists) {
        // Ensure snapshot.value is treated as Map<dynamic, dynamic>
        Map<dynamic, dynamic> allUserTokens = snapshot.value as Map;
        List<String> tokenList = [];
        
        allUserTokens.forEach((userId, userData) {
          // Check if userData is a Map and contains 'token'
          if (userData is Map && userData['token'] != null) {
            tokenList.add(userData['token'] as String);
          }
        });

        if (tokenList.isNotEmpty) {
          // Send notification to all tokens
          await _sendNotificationToTokens(
            tokens: tokenList,
            title: title,
            body: body,
            data: data,
          );
        }
      }
    } catch (e) {
      print('Error sending notification: $e');
    }
  }

  // Send notification to specific tokens
  Future<void> _sendNotificationToTokens({
    required List<String> tokens,
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    final Uri url = Uri.parse('https://fcm.googleapis.com/fcm/send');
    
    final Map<String, dynamic> notification = {
      'title': title,
      'body': body,
      'sound': 'default',
    };

    final Map<String, dynamic> payload = {
      'notification': notification,
      'priority': 'high',
      'data': data ?? {},
      // FCM's /send endpoint recommends sending to a maximum of 1000 registration tokens at once.
      // For larger lists, you'd need to split 'tokens' into chunks.
      'registration_ids': tokens,
    };

    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'key=$_serverKey',
    };

    try {
      final http.Response response = await http.post(
        url,
        headers: headers,
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {
        print('Notification sent successfully');
      } else {
        print('Failed to send notification: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error sending notification via HTTP: $e');
    }
  }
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
  
  final ImagePicker _picker = ImagePicker();
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref('illakkiyam_notes'); // New RTDB collection
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance; // To get current user info
  final Uuid _uuid = const Uuid(); // For generating unique IDs
  final NotificationService _notificationService = NotificationService(); // Notification service

  bool _isLoading = false; // To show loading state during upload

  final List<String> _categories = [
    'இலக்கணம்',
    'இலக்கியம்',
    'கவிதை',
    'வரலாறு',
    'நாடகம்',
    'கட்டுரை',
  ];

  @override
  void initState() {
    super.initState();
    // Initialize notification service
    _notificationService.initialize();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  Future<void> _submitDocument() async {
    if (!_formKey.currentState!.validate()) {
      return; // Form is not valid
    }
    if (_documentFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ஆவணத்தைத் தேர்ந்தெடுக்கவும்.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_thumbnailFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('சிறுபடத்தைத் தேர்ந்தெடுக்கவும்.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Ensure user is authenticated before proceeding with upload,
    // as Realtime Database rules for `illakkiyam_notes` require `auth.uid`.
    final User? currentUser = _auth.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ஆவணத்தைப் பதிவேற்ற உள்நுழையவும்.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final String documentId = _uuid.v4(); // Generate a unique ID for the document

      // 1. Upload Document to Firebase Storage
      final documentExtension = _documentFile!.path.split('.').last;
      final documentRef = _storage.ref().child('illakkiyam_notes_documents/$documentId.$documentExtension');
      await documentRef.putFile(_documentFile!);
      final documentDownloadUrl = await documentRef.getDownloadURL();

      // 2. Upload Thumbnail to Firebase Storage
      final thumbnailExtension = _thumbnailFile!.path.split('.').last;
      final thumbnailRef = _storage.ref().child('illakkiyam_notes_thumbnails/$documentId.$thumbnailExtension');
      await thumbnailRef.putFile(_thumbnailFile!);
      final thumbnailDownloadUrl = await thumbnailRef.getDownloadURL();

      // Get current user information (already checked for null above)
      final String uploaderId = currentUser.uid; // Now guaranteed to be non-null
      final String uploaderName = currentUser.displayName ?? 'Unknown User';
      final String uploaderEmail = currentUser.email ?? 'unknown@example.com';

      // 3. Save Metadata to Realtime Database
      await _databaseRef.child(documentId).set({
        'id': documentId,
        'title': _titleController.text.trim(),
        'author': _authorController.text.trim(),
        'category': _selectedCategory,
        'documentUrl': documentDownloadUrl,
        'documentFileName': _documentFile!.path.split('/').last,
        'thumbnailUrl': thumbnailDownloadUrl,
        'uploaderId': uploaderId,
        'uploaderName': uploaderName,
        'uploaderEmail': uploaderEmail,
        'timestamp': ServerValue.timestamp, // Firebase server timestamp
      });

      // 4. Send notification to all users about the new resource
      await _notificationService.sendNotificationToAllUsers(
        title: 'புதிய இலக்கியக் குறிப்பு!',
        body: '${_titleController.text.trim()} - ${_selectedCategory}',
        data: {
          'documentId': documentId,
          'category': _selectedCategory,
          'title': _titleController.text.trim(),
        },
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ஆவணம் வெற்றிகரமாக பதிவேற்றப்பட்டது!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context); // Go back after successful upload

    } catch (e) {
      print('Error uploading document: $e'); // Log the error for debugging
      String errorMessage = 'ஆவணத்தைப் பதிவேற்றுவதில் பிழை ஏற்பட்டது.';
      if (e is FirebaseException && e.message != null) {
        errorMessage += ' (${e.message})';
      } else {
        errorMessage += ' ($e)';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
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
              onPressed: _isLoading ? null : _submitDocument, // Disable button while loading
              style: ElevatedButton.styleFrom(
                backgroundColor: BlueTheme.lightBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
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
            // Using pickFiles() for generic files or pickMedia() for images/videos
            // Here, you might intend to pick a specific file type (e.g., PDF)
            // For now, sticking with pickMedia as in your original code.
            final XFile? pickedFile = await _picker.pickMedia(); 
            if (pickedFile != null) {
              setState(() {
                _documentFile = File(pickedFile.path);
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
            final XFile? pickedFile = await _picker.pickImage(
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
