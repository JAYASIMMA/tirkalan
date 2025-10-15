import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';

// Enhanced Blue color scheme with gradients and depth
class BlueTheme {
  static const Color primaryBlue = Color(0xFF0F172A);
  static const Color lightBlue = Color(0xFF3B82F6);
  static const Color accentBlue = Color(0xFF60A5FA);
  static const Color backgroundBlue = Color(0xFFF0F9FF);
  static const Color cardBlue = Color(0xFFE0F2FE);
  static const Color darkBlue = Color(0xFF1E40AF);
  static const Color gradientStart = Color(0xFF2563EB);
  static const Color gradientEnd = Color(0xFF1D4ED8);
  static const Color shimmerLight = Color(0xFFBAE6FD);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
}

class BlogWritePage extends StatefulWidget {
  final String? existingPostId;
  final Map<String, dynamic>? existingPostData;
  
  const BlogWritePage({
    super.key,
    this.existingPostId,
    this.existingPostData,
  });

  @override
  State<BlogWritePage> createState() => _BlogWritePageState();
}

class _BlogWritePageState extends State<BlogWritePage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _authorNameController = TextEditingController();
  final _tagsController = TextEditingController();
  
  String _selectedStatus = 'draft';
  String _selectedCategory = 'பொது';
  File? _coverImage;
  bool _isLoading = false;
  String? _existingCoverImageUrl;
  bool _isEditMode = false;
  
  late AnimationController _fabController;
  late AnimationController _progressController;
  
  final List<String> _statusOptions = ['draft', 'published', 'archived'];
  final List<String> _statusLabels = ['வரைவு', 'வெளியிடப்பட்டது', 'காப்பகம்'];
  
  final List<String> _categories = [
    'பொது',
    'தமிழ் இலக்கியம்',
    'வரலாறு',
    'கலை',
    'அறிவியல்',
    'தொழில்நுட்பம்',
    'கல்வி',
    'உணவு',
    'பயணம்',
    'வாழ்க்கை'
  ];

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _loadUserData();
    _checkEditMode();
  }

  void _loadUserData() {
    final user = _auth.currentUser;
    if (user != null) {
      _authorNameController.text = user.displayName ?? 'எழுத்தாளர்';
    } else {
      _authorNameController.text = 'எழுத்தாளர் பெயர்';
    }
  }

  void _checkEditMode() {
    if (widget.existingPostId != null && widget.existingPostData != null) {
      _isEditMode = true;
      _populateFieldsForEdit();
    }
  }

  void _populateFieldsForEdit() {
    final data = widget.existingPostData!;
    
    _titleController.text = data['title'] ?? '';
    _contentController.text = data['content'] ?? '';
    _authorNameController.text = data['authorName'] ?? '';
    _tagsController.text = (data['tags'] as List<dynamic>?)?.join(', ') ?? '';
    
    setState(() {
      _selectedCategory = data['category'] ?? 'பொது';
      _selectedStatus = data['status'] ?? 'draft';
      _existingCoverImageUrl = data['coverImageUrl']; 
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _authorNameController.dispose();
    _tagsController.dispose();
    _fabController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  Future<void> _updatePost() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('பயனர் உள்நுழையவில்லை');
    }

    if (widget.existingPostId == null) {
      throw Exception('புதுப்பிக்க பதிவு ஐடி இல்லை');
    }

    String? coverImageUrlToSave = _existingCoverImageUrl;

    if (_coverImage != null) {
      coverImageUrlToSave = await _uploadImageToStorage(
        _coverImage!, 
        widget.existingPostId!
      );
    }

    Map<String, dynamic> updatedPostData = {
      'title': _titleController.text.trim(),
      'content': _contentController.text.trim(),
      'authorName': _authorNameController.text.trim(),
      'category': _selectedCategory,
      'tags': _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList(),
      'status': _selectedStatus,
      'coverImageUrl': coverImageUrlToSave,
      'updatedAt': ServerValue.timestamp,
    };

    await _database.child('posts').child(widget.existingPostId!).update(updatedPostData);
    
    if (user.displayName != _authorNameController.text.trim()) {
      await user.updateDisplayName(_authorNameController.text.trim());
    }
  }

  Future<void> _createPost(String status) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('பயனர் உள்நுழையவில்லை');
    }

    final newPostRef = _database.child('posts').push();
    final postId = newPostRef.key!;

    String? coverImageUrl = null;
    if (_coverImage != null) {
      coverImageUrl = await _uploadImageToStorage(_coverImage!, postId);
    }

    Map<String, dynamic> postData = {
      'id': postId,
      'title': _titleController.text.trim(),
      'content': _contentController.text.trim(),
      'authorName': _authorNameController.text.trim(),
      'authorId': user.uid,
      'category': _selectedCategory,
      'tags': _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList(),
      'status': status,
      'coverImageUrl': coverImageUrl,
      'authorProfileImageUrl': user.photoURL,
      'createdAt': ServerValue.timestamp,
      'updatedAt': ServerValue.timestamp,
      'viewCount': 0,
      'likeCount': 0,
    };

    await newPostRef.set(postData);
  }

  void _saveDraft() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);
    _progressController.forward();
    
    try {
      if (_isEditMode) {
        await _updatePost();
      } else {
        await _createPost('draft');
      }
      
      if (mounted) {
        _showSuccessSnackBar('வரைவு வெற்றிகரமாக சேமிக்கப்பட்டது!');
      }
      
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('பிழை: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _progressController.reset();
      }
    }
  }

  void _publishPost() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    bool? confirmed = await _showPublishDialog();

    if (confirmed == true) {
      setState(() => _isLoading = true);
      _progressController.repeat();
      
      try {
        if (_isEditMode) {
          await _updatePost();
        } else {
          await _createPost(_selectedStatus);
        }
        
        if (mounted) {
          _showSuccessSnackBar(
            _isEditMode 
                ? 'கட்டுரை வெற்றிகரமாக புதுப்பிக்கப்பட்டது!'
                : (_selectedStatus == 'published' 
                    ? 'கட்டுரை வெற்றிகரமாக வெளியிடப்பட்டது!'
                    : 'கட்டுரை வரைவாக சேமிக்கப்பட்டது!')
          );
          
          if (_isEditMode) {
            Navigator.of(context).pop(true);
          } else {
            _clearForm();
          }
        }
        
      } catch (e) {
        if (mounted) {
          _showErrorSnackBar('பிழை: ${e.toString()}');
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
          _progressController.reset();
        }
      }
    }
  }

  Future<bool?> _showPublishDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: BlueTheme.backgroundBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _isEditMode ? Icons.edit_note : Icons.publish,
                  color: BlueTheme.lightBlue,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _isEditMode ? 'கட்டுரை புதுப்பிப்பு' : 'கட்டுரை வெளியீடு',
                  style: const TextStyle(
                    color: BlueTheme.primaryBlue,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            _isEditMode 
                ? 'உங்கள் கட்டுரையின் மாற்றங்களை சேமிக்க விரும்புகிறீர்களா?'
                : (_selectedStatus == 'published' 
                    ? 'உங்கள் கட்டுரையை வெளியிட விரும்புகிறீர்களா?'
                    : 'கட்டுரையை வரைவாக சேமிக்க விரும்புகிறீர்களா?'),
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 16,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text(
                'ரத்து',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: BlueTheme.lightBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                _isEditMode 
                    ? 'புதுப்பிக்கவும்'
                    : (_selectedStatus == 'published' ? 'வெளியிடவும்' : 'சேமிக்கவும்'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: BlueTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  BlueTheme.backgroundBlue,
                  Colors.white,
                  BlueTheme.cardBlue,
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),
          
          // Main content
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Enhanced App Bar
              SliverAppBar(
                expandedHeight: 140,
                floating: false,
                pinned: true,
                elevation: 0,
                backgroundColor: Colors.transparent,
                leading: FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  child: Container(
                    margin: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: BlueTheme.lightBlue.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: BlueTheme.darkBlue),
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
                          BlueTheme.darkBlue,
                        ],
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(32),
                        bottomRight: Radius.circular(32),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: BlueTheme.lightBlue.withOpacity(0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Decorative circles
                        Positioned(
                          top: -20,
                          right: -20,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -30,
                          left: -30,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.08),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  title: FadeInDown(
                    duration: const Duration(milliseconds: 600),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _isEditMode ? "வலைப்பதிவு திருத்துக" : "வலைப்பதிவு எழுதுக",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 3,
                          width: 60,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  centerTitle: true,
                ),
                actions: [
                  FadeInRight(
                    duration: const Duration(milliseconds: 800),
                    child: Container(
                      margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: BlueTheme.lightBlue.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.save_outlined, color: BlueTheme.darkBlue),
                        onPressed: _saveDraft,
                        tooltip: 'வரைவு சேமிக்கவும்',
                      ),
                    ),
                  ),
                ],
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 180),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FadeInUp(
                            duration: const Duration(milliseconds: 600),
                            child: _buildEnhancedCoverImageSection(),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          FadeInUp(
                            delay: const Duration(milliseconds: 200),
                            duration: const Duration(milliseconds: 600),
                            child: _buildEnhancedTitleSection(),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          FadeInUp(
                            delay: const Duration(milliseconds: 400),
                            duration: const Duration(milliseconds: 600),
                            child: _buildEnhancedAuthorCategorySection(),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          FadeInUp(
                            delay: const Duration(milliseconds: 600),
                            duration: const Duration(milliseconds: 600),
                            child: _buildEnhancedContentSection(),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          FadeInUp(
                            delay: const Duration(milliseconds: 800),
                            duration: const Duration(milliseconds: 600),
                            child: _buildEnhancedTagsStatusSection(),
                          ),
                        ],
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
          
          // Floating action buttons
          if (!_isLoading)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: FadeInUp(
                delay: const Duration(milliseconds: 1000),
                duration: const Duration(milliseconds: 600),
                child: _buildFloatingActionButtons(),
              ),
            ),
          
          // Loading overlay
          if (_isLoading)
            Container(
              color: Colors.black45,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: BlueTheme.lightBlue.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(
                        color: BlueTheme.lightBlue,
                        strokeWidth: 3,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'சேமிக்கிறது...',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEnhancedCoverImageSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  BlueTheme.backgroundBlue,
                  Colors.white,
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [BlueTheme.lightBlue, BlueTheme.accentBlue],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: BlueTheme.lightBlue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.image, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  'கவர் படம்',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
          
          // Image container
          Padding(
            padding: const EdgeInsets.all(20),
            child: GestureDetector(
              onTap: _pickCoverImage,
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: BlueTheme.accentBlue.withOpacity(0.3),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: _coverImage != null
                          ? Image.file(
                              _coverImage!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            )
                          : (_existingCoverImageUrl != null && _existingCoverImageUrl!.isNotEmpty
                              ? Image.network(
                                  _existingCoverImageUrl!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      color: BlueTheme.backgroundBlue,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          value: loadingProgress.expectedTotalBytes != null
                                              ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                              : null,
                                          valueColor: const AlwaysStoppedAnimation<Color>(BlueTheme.lightBlue),
                                        ),
                                      ),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: BlueTheme.backgroundBlue,
                                    child: const Center(
                                      child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
                                    ),
                                  ),
                                )
                              : Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        BlueTheme.backgroundBlue,
                                        BlueTheme.cardBlue.withOpacity(0.5),
                                      ],
                                    ),
                                  ),
                                  child: const Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_photo_alternate_outlined,
                                          size: 56,
                                          color: BlueTheme.accentBlue,
                                        ),
                                        SizedBox(height: 12),
                                        Text(
                                          'கவர் படம் தேர்ந்தெடுக்க அழுத்தவும்',
                                          style: TextStyle(
                                            color: BlueTheme.darkBlue,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )),
                    ),
                    
                    // Overlay gradient
                    if (_coverImage != null || (_existingCoverImageUrl != null && _existingCoverImageUrl!.isNotEmpty))
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.3),
                              ],
                            ),
                          ),
                        ),
                      ),
                    
                    // Edit icon
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.edit,
                          color: BlueTheme.lightBlue,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedTitleSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  BlueTheme.backgroundBlue,
                  Colors.white,
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [BlueTheme.lightBlue, BlueTheme.accentBlue],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: BlueTheme.lightBlue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.title_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  'தலைப்பு',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: 'உங்கள் கட்டுரையின் தலைப்பை எழுதவும்...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                filled: true,
                fillColor: BlueTheme.backgroundBlue.withOpacity(0.3),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: BlueTheme.cardBlue.withOpacity(0.5)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: BlueTheme.lightBlue, width: 2.5),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Colors.red[300]!, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'தலைப்பு அவசியம்';
                }
                if (value.trim().length < 3) {
                  return 'தலைப்பு குறைந்தது 3 எழுத்துக்கள் இருக்க வேண்டும்';
                }
                return null;
              },
              maxLines: 2,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: BlueTheme.primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedAuthorCategorySection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  BlueTheme.backgroundBlue,
                  Colors.white,
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [BlueTheme.lightBlue, BlueTheme.accentBlue],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: BlueTheme.lightBlue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.person_outline_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  'எழுத்தாளர் மற்றும் பிரிவு',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextFormField(
                  controller: _authorNameController,
                  decoration: InputDecoration(
                    labelText: 'எழுத்தாளர் பெயர்',
                    labelStyle: const TextStyle(color: BlueTheme.darkBlue),
                    prefixIcon: const Icon(Icons.edit, color: BlueTheme.accentBlue),
                    filled: true,
                    fillColor: BlueTheme.backgroundBlue.withOpacity(0.3),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: BlueTheme.cardBlue.withOpacity(0.5)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: BlueTheme.lightBlue, width: 2.5),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.red[300]!, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'எழுத்தாளர் பெயர் அவசியம்';
                    }
                    return null;
                  },
                  style: const TextStyle(fontSize: 16, color: BlueTheme.primaryBlue),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: InputDecoration(
                    labelText: 'பிரிவு',
                    labelStyle: const TextStyle(color: BlueTheme.darkBlue),
                    prefixIcon: const Icon(Icons.category_outlined, color: BlueTheme.accentBlue),
                    filled: true,
                    fillColor: BlueTheme.backgroundBlue.withOpacity(0.3),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: BlueTheme.cardBlue.withOpacity(0.5)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: BlueTheme.lightBlue, width: 2.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Text(
                        category,
                        style: const TextStyle(color: BlueTheme.primaryBlue),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                  dropdownColor: Colors.white,
                  icon: const Icon(Icons.arrow_drop_down_circle, color: BlueTheme.accentBlue),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedContentSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  BlueTheme.backgroundBlue,
                  Colors.white,
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [BlueTheme.lightBlue, BlueTheme.accentBlue],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: BlueTheme.lightBlue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.article_outlined, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  'கட்டுரை உள்ளடக்கம்',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextFormField(
              controller: _contentController,
              decoration: InputDecoration(
                hintText: 'உங்கள் கட்டுரையின் உள்ளடக்கத்தை இங்கே எழுதவும்...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                filled: true,
                fillColor: BlueTheme.backgroundBlue.withOpacity(0.3),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: BlueTheme.cardBlue.withOpacity(0.5)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: BlueTheme.lightBlue, width: 2.5),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Colors.red[300]!, width: 1.5),
                ),
                contentPadding: const EdgeInsets.all(20),
              ),
              maxLines: 15,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'கட்டுரை உள்ளடக்கம் அவசியம்';
                }
                if (value.trim().length < 50) {
                  return 'கட்டுரை குறைந்தது 50 எழுத்துக்கள் இருக்க வேண்டும்';
                }
                return null;
              },
              style: const TextStyle(
                fontSize: 16,
                height: 1.6,
                color: BlueTheme.primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedTagsStatusSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  BlueTheme.backgroundBlue,
                  Colors.white,
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [BlueTheme.lightBlue, BlueTheme.accentBlue],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: BlueTheme.lightBlue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.label_outline_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  'குறிச்சொற்கள் மற்றும் நிலை',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextFormField(
                  controller: _tagsController,
                  decoration: InputDecoration(
                    labelText: 'குறிச்சொற்கள் (காற்புள்ளி மூலம் பிரிக்கவும்)',
                    labelStyle: const TextStyle(color: BlueTheme.darkBlue),
                    hintText: 'எடுத்துக்காட்டு: தொழில்நுட்பம், செய்தி, கல்வி',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: const Icon(Icons.tag, color: BlueTheme.accentBlue),
                    filled: true,
                    fillColor: BlueTheme.backgroundBlue.withOpacity(0.3),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: BlueTheme.cardBlue.withOpacity(0.5)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: BlueTheme.lightBlue, width: 2.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  ),
                  style: const TextStyle(fontSize: 16, color: BlueTheme.primaryBlue),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedStatus,
                  decoration: InputDecoration(
                    labelText: 'பதிவின் நிலை',
                    labelStyle: const TextStyle(color: BlueTheme.darkBlue),
                    prefixIcon: const Icon(Icons.flag_outlined, color: BlueTheme.accentBlue),
                    filled: true,
                    fillColor: BlueTheme.backgroundBlue.withOpacity(0.3),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: BlueTheme.cardBlue.withOpacity(0.5)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: BlueTheme.lightBlue, width: 2.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  ),
                  items: _statusOptions.asMap().entries.map((entry) {
                    int idx = entry.key;
                    String status = entry.value;
                    return DropdownMenuItem<String>(
                      value: status,
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: status == 'published'
                                  ? BlueTheme.success
                                  : status == 'draft'
                                      ? BlueTheme.warning
                                      : Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _statusLabels[idx],
                            style: const TextStyle(color: BlueTheme.primaryBlue),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedStatus = value);
                    }
                  },
                  dropdownColor: Colors.white,
                  icon: const Icon(Icons.arrow_drop_down_circle, color: BlueTheme.accentBlue),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButtons() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton(
            onPressed: _isLoading ? null : _publishPost,
            style: ElevatedButton.styleFrom(
              backgroundColor: BlueTheme.lightBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 8,
              shadowColor: BlueTheme.lightBlue.withOpacity(0.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isEditMode
                      ? Icons.update_rounded
                      : (_selectedStatus == 'published'
                          ? Icons.publish_rounded
                          : Icons.save_rounded),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  _isEditMode
                      ? 'புதுப்பிக்கவும்'
                      : (_selectedStatus == 'published' ? 'வெளியிடவும்' : 'சேமிக்கவும்'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          if (!_isEditMode) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _isLoading ? null : _clearForm,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                side: const BorderSide(color: BlueTheme.lightBlue, width: 2.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                backgroundColor: Colors.white,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.clear_all_rounded, color: BlueTheme.lightBlue, size: 24),
                  SizedBox(width: 12),
                  Text(
                    'படிவத்தை அழி',
                    style: TextStyle(
                      color: BlueTheme.lightBlue,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _pickCoverImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _coverImage = File(image.path);
          _existingCoverImageUrl = null;
        });
        
        if (mounted) {
          _showSuccessSnackBar('படம் தேர்ந்தெடுக்கப்பட்டது');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('படம் தேர்ந்தெடுப்பதில் பிழை: ${e.toString()}');
      }
    }
  }

  void _clearForm() {
    _titleController.clear();
    _contentController.clear();
    _tagsController.clear();
    setState(() {
      _selectedStatus = 'draft';
      _selectedCategory = 'பொது';
      _coverImage = null;
      _existingCoverImageUrl = null;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.white),
            SizedBox(width: 12),
            Text('படிவம் அழிக்கப்பட்டது'),
          ],
        ),
        backgroundColor: BlueTheme.warning,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<String?> _uploadImageToStorage(File imageFile, String postId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('படம் பதிவேற்ற பயனர் உள்நுழையவில்லை');
      }

      final imageRef = _storage
          .ref()
          .child('blog_covers')
          .child(user.uid)
          .child(postId)
          .child('cover.jpg');
      
      final uploadTask = imageRef.putFile(imageFile);
      final snapshot = await uploadTask.whenComplete(() => {});
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } on FirebaseException catch (e) {
      print('Firebase Storage Error: ${e.code} - ${e.message}');
      throw Exception('படம் பதிவேற்றுவதில் Firebase பிழை: ${e.message}');
    } catch (e) {
      print('General Image Upload Error: $e');
      throw Exception('படம் பதிவேற்றுவதில் பிழை: ${e.toString()}');
    }
  }
}