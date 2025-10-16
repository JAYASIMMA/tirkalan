// exam_resources_page.dart
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:pdfrx/pdfrx.dart'; // Import the pdfrx package
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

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

// Notification Service for handling push notifications
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final String _serverKey = 'YOUR_FIREBASE_SERVER_KEY'; // Replace with your FCM server key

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
        Map<dynamic, dynamic> tokens = snapshot.value as Map;
        List<String> tokenList = [];
        
        tokens.forEach((key, value) {
          if (value['token'] != null) {
            tokenList.add(value['token']);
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
        print('Failed to send notification: ${response.body}');
      }
    } catch (e) {
      print('Error sending notification: $e');
    }
  }
}

// Main Exam Resources Page - Shows all uploaded resources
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
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _loadResources();
  }

  void _initializeNotifications() async {
    await _notificationService.initialize();
    
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a message whilst in the foreground!');
      print('Message data: ${message.data}');
      
      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${message.notification?.title}: ${message.notification?.body}'),
            backgroundColor: Colors.blue,
          ),
        );
      }
    });

    // Handle background messages
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('A new onMessageOpenedApp event was published!');
      // Navigate to the relevant screen based on the message data
    });
  }

  void _loadResources() async {
    setState(() => _isLoading = true);
    
    try {
      final snapshot = await _database.child('exam_resources').get();
      
      if (snapshot.exists && snapshot.value != null) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        List<Map<String, dynamic>> loadedResources = [];
        
        data.forEach((key, value) {
          final resource = Map<String, dynamic>.from(value as Map);
          resource['id'] = key;
          loadedResources.add(resource);
        });
        
        loadedResources.sort((a, b) => 
          (b['timestamp'] ?? 0).compareTo(a['timestamp'] ?? 0)
        );
        
        setState(() {
          _resources = loadedResources;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('வளங்களை ஏற்றுவதில் பிழை: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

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
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddResourcePage(),
              ),
            );
            if (result == true) {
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

  Widget _buildCategoryFilter() {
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
          onTap: () => _showResourceDetails(resource),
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

  void _showResourceDetails(Map<String, dynamic> resource) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75, // Increased height for more content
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
                    // New "View PDF" button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context); // Close the bottom sheet
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PdfViewerPage(
                                pdfUrl: resource['pdfUrl'],
                                title: resource['examName'] ?? 'PDF பார்வையாளர்',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.visibility, color: Colors.white),
                        label: const Text(
                          'PDF ஐப் பார்க்கவும்',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BlueTheme.primaryBlue, // A slightly darker blue
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16), // Spacing between buttons
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('PDF பதிவிறக்கம் தொடங்குகிறது...'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          // TODO: Implement actual PDF download logic here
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
                          backgroundColor: BlueTheme.lightBlue,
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

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'தெரியவில்லை';
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return '${date.day}/${date.month}/${date.year}';
  }
}

// Add Resource Page - Upload new exam resources
class AddResourcePage extends StatefulWidget {
  const AddResourcePage({super.key});

  @override
  State<AddResourcePage> createState() => _AddResourcePageState();
}

class _AddResourcePageState extends State<AddResourcePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _examNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  
  String _selectedCategory = 'TNPSC';
  File? _selectedFile;
  String? _selectedFileName;
  bool _isUploading = false;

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

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final NotificationService _notificationService = NotificationService();

  @override
  void dispose() {
    _examNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickPDFFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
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

  Future<void> _uploadResource() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF கோப்பைத் தேர்ந்தெடுக்கவும்!')),
      );
      return;
    }

    User? currentUser = _auth.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('நீங்கள் உள்நுழைந்திருக்க வேண்டும்!')),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      String fileName = 'exam_resources/${currentUser.uid}/${DateTime.now().millisecondsSinceEpoch}_${_selectedFileName ?? 'document.pdf'}';
      Reference storageRef = _storage.ref().child(fileName);
      
      UploadTask uploadTask = storageRef.putFile(_selectedFile!);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      DatabaseReference newResourceRef = _database.child('exam_resources').push();
      String resourceId = newResourceRef.key ?? '';
      
      await newResourceRef.set({
        'id': resourceId,
        'examName': _examNameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'category': _selectedCategory,
        'pdfUrl': downloadUrl,
        'fileName': _selectedFileName ?? 'document.pdf',
        'uploaderId': currentUser.uid,
        'uploaderName': currentUser.displayName ?? 'அறியப்படாதவர்',
        'uploaderEmail': currentUser.email ?? 'மின்னஞ்சல் இல்லை',
        'timestamp': ServerValue.timestamp,
      });

      // Send notification to all users about the new resource
      await _notificationService.sendNotificationToAllUsers(
        title: 'புதிய தேர்வு வளம்!',
        body: '${_examNameController.text.trim()} - $_selectedCategory',
        data: {
          'resourceId': resourceId,
          'category': _selectedCategory,
          'title': _examNameController.text.trim(),
        },
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('வளம் வெற்றிகரமாகப் பதிவேற்றப்பட்டது!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } on FirebaseException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('பதிவேற்றத்தில் பிழை: ${e.message}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('பதிவேற்றத்தில் பிழை: $e')),
      );
    } finally {
      setState(() => _isUploading = false);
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
                onPressed: _isUploading ? null : _uploadResource,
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
                                BlueTheme.darkBlue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'பதிவேற்றம் நடைபெறுகிறது...',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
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

// Simplified PdfViewerPage widget without pagination
class PdfViewerPage extends StatefulWidget {
  final String pdfUrl;
  final String title;

  const PdfViewerPage({super.key, required this.pdfUrl, required this.title});

  @override
  State<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  final PdfViewerController _pdfViewerController = PdfViewerController();
  bool _isLoading = true;

  @override
  void dispose() {
    // Remove the dispose call for PdfViewerController as it doesn't exist in this version
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: BlueTheme.primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Zoom controls only
          IconButton(
            icon: const Icon(Icons.zoom_in),
            onPressed: () {
              _pdfViewerController.zoomUp();
            },
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out),
            onPressed: () {
              _pdfViewerController.zoomDown();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          PdfViewer.uri(
            Uri.parse(widget.pdfUrl),
            controller: _pdfViewerController,
            params: const PdfViewerParams(
              minScale: 1.0,
              maxScale: 5.0,
              enableTextSelection: true,
            )
            ),
        ],
      ),
    );
  }
}