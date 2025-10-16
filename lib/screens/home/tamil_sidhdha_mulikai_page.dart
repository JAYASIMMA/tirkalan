import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class TamilSidhdhaMulikaiPage extends StatefulWidget {
  const TamilSidhdhaMulikaiPage({super.key});

  @override
  State<TamilSidhdhaMulikaiPage> createState() => _TamilSidhdhaMulikaiPageState();
}

class _TamilSidhdhaMulikaiPageState extends State<TamilSidhdhaMulikaiPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _imagePicker = ImagePicker();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  List<MulikaiEntry> _mulikaiList = [];
  bool _isLoading = true;
  String _searchQuery = '';
  bool _isTamil = true; // Language toggle
  
  // Language translations
  final Map<String, String> _translations = {
    'app_title': 'சித்த மூலிகை',
    'app_subtitle': 'Tamil Siddha Herbs',
    'search_hint': 'மூலிகைகளைத் தேடவும்...',
    'search_hint_en': 'Search herbs...',
    'no_data': 'இதுவரை மூலிகைகள் எதுவும் இல்லை',
    'no_data_en': 'No herbs available yet',
    'add_hint': 'மூலிகைகளைச் சேர்க்க + பொத்தானைப் பயன்படுத்தவும்',
    'add_hint_en': 'Use + button to add herbs',
    'add_mulikai': 'மூலிகை சேர்க்க',
    'add_mulikai_en': 'Add Herb',
    'my_posts': 'எனது பதிவுகள்',
    'my_posts_en': 'My Posts',
    'language': 'மொழி',
    'language_en': 'Language',
  };
  
  @override
  void initState() {
    super.initState();
    _fetchMulikaiData();
  }
  
  Future<void> _fetchMulikaiData() async {
    try {
      QuerySnapshot querySnapshot = await _firestore
          .collection('tamil_mulikai')
          .orderBy('createdAt', descending: true)
          .get();
      
      List<MulikaiEntry> mulikaiList = [];
      
      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        mulikaiList.add(MulikaiEntry(
          id: doc.id,
          name: data['name'] ?? '',
          title: data['title'] ?? '',
          details: data['details'] ?? '',
          author: data['author'] ?? '',
          reference: data['reference'] ?? '',
          imageUrl: data['imageUrl'] ?? '',
          createdAt: data['createdAt'] ?? Timestamp.now(),
          userId: data['userId'] ?? '',
        ));
      }
      
      setState(() {
        _mulikaiList = mulikaiList;
        _isLoading = false;
      });
    } catch (e) {
      print('Error fetching mulikai data: $e');
      setState(() {
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isTamil ? 'தரவைப் பெறுவதில் பிழை: $e' : 'Error fetching data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  bool _isAdmin() {
    return _auth.currentUser?.displayName == 'jayasimma-admin';
  }
  
  bool _isAuthor(String authorName) {
    return _auth.currentUser?.displayName == authorName;
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Language Toggle Button
          FloatingActionButton.extended(
            onPressed: () {
              setState(() {
                _isTamil = !_isTamil;
              });
            },
            backgroundColor: Colors.blue,
            icon: const Icon(Icons.language, color: Colors.white),
            label: Text(
              _isTamil ? 'EN' : 'தமிழ்',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Add Mulikai Button
          FloatingActionButton.extended(
            onPressed: () => _navigateToAddMulikai(),
            backgroundColor: Colors.lightGreen,
            icon: const Icon(Icons.add, color: Colors.white),
            label: Text(
              _isTamil ? _translations['add_mulikai']! : _translations['add_mulikai_en']!,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'HindMadurai',
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE8F5E9),
              Colors.white,
              Color(0xFFF1F8E9),
            ],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            // Custom App Bar
            SliverAppBar(
              expandedHeight: 180,
              floating: false,
              pinned: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.lightGreen.shade400,
                        Colors.lightGreen.shade600,
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 40,
                        right: -30,
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -20,
                        left: -30,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FadeInDown(
                              duration: const Duration(milliseconds: 800),
                              child: const Icon(
                                Icons.eco,
                                size: 60,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            FadeInUp(
                              duration: const Duration(milliseconds: 800),
                              child: Text(
                                _isTamil ? _translations['app_title']! : _translations['app_subtitle']!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'HindMadurai',
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            FadeInUp(
                              delay: const Duration(milliseconds: 200),
                              duration: const Duration(milliseconds: 800),
                              child: Text(
                                _isTamil ? _translations['app_subtitle']! : _translations['app_title']!,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                // My Posts Button
                FadeInRight(
                  duration: const Duration(milliseconds: 600),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.person, color: Colors.white),
                      tooltip: _isTamil ? _translations['my_posts']! : _translations['my_posts_en']!,
                      onPressed: () => _navigateToMyPosts(),
                    ),
                  ),
                ),
              ],
            ),
            
            // Search Bar
            SliverToBoxAdapter(
              child: FadeIn(
                duration: const Duration(milliseconds: 800),
                delay: const Duration(milliseconds: 200),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.lightGreen.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: _isTamil ? _translations['search_hint']! : _translations['search_hint_en']!,
                        hintStyle: TextStyle(
                          color: Colors.grey.shade500,
                          fontFamily: 'HindMadurai',
                        ),
                        prefixIcon: const Icon(Icons.search, color: Colors.lightGreen),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            // Mulikai List
            _isLoading
                ? const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Colors.lightGreen,
                      ),
                    ),
                  )
                : _mulikaiList.isEmpty
                    ? SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.eco_outlined,
                                size: 80,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _isTamil ? _translations['no_data']! : _translations['no_data_en']!,
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey.shade600,
                                  fontFamily: 'HindMadurai',
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _isTamil ? _translations['add_hint']! : _translations['add_hint_en']!,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade500,
                                  fontFamily: 'HindMadurai',
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final mulikai = _mulikaiList[index];
                              
                              // Filter based on search query
                              if (_searchQuery.isNotEmpty &&
                                  !mulikai.name.toLowerCase().contains(_searchQuery.toLowerCase()) &&
                                  !mulikai.title.toLowerCase().contains(_searchQuery.toLowerCase())) {
                                return const SizedBox.shrink();
                              }
                              
                              return FadeInUp(
                                delay: Duration(milliseconds: 100 * index),
                                duration: const Duration(milliseconds: 600),
                                child: _buildMulikaiCard(mulikai, index),
                              );
                            },
                            childCount: _mulikaiList.length,
                          ),
                        ),
                      ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMulikaiCard(MulikaiEntry mulikai, int index) {
    final canEdit = _isAdmin() || _isAuthor(mulikai.author);
    final canDelete = _isAdmin();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.lightGreen.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _navigateToMulikaiDetails(mulikai),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section with Action Buttons
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    child: mulikai.imageUrl.isNotEmpty
                        ? Image.network(
                            mulikai.imageUrl,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 180,
                                width: double.infinity,
                                color: Colors.lightGreen.shade100,
                                child: const Icon(
                                  Icons.eco,
                                  size: 60,
                                  color: Colors.lightGreen,
                                ),
                              );
                            },
                          )
                        : Container(
                            height: 180,
                            width: double.infinity,
                            color: Colors.lightGreen.shade100,
                            child: const Icon(
                              Icons.eco,
                              size: 60,
                              color: Colors.lightGreen,
                            ),
                          ),
                  ),
                  // Action Buttons
                  if (canEdit || canDelete)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (canEdit)
                            Container(
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.9),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.edit, color: Colors.white, size: 20),
                                onPressed: () => _navigateToEditMulikai(mulikai),
                                tooltip: _isTamil ? 'திருத்து' : 'Edit',
                              ),
                            ),
                          if (canDelete)
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.9),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.white, size: 20),
                                onPressed: () => _confirmDelete(mulikai),
                                tooltip: _isTamil ? 'நீக்கு' : 'Delete',
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
              
              // Content Section
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name and Title
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            mulikai.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E3A8A),
                              fontFamily: 'HindMadurai',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.lightGreen.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            mulikai.title,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.lightGreen.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Details Preview
                    Text(
                      mulikai.details.length > 100
                          ? '${mulikai.details.substring(0, 100)}...'
                          : mulikai.details,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        height: 1.4,
                        fontFamily: 'HindMadurai',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Author and Reference
                    Row(
                      children: [
                        Icon(
                          Icons.person,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            mulikai.author,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.book,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            mulikai.reference.isNotEmpty
                                ? mulikai.reference.length > 15
                                    ? '${mulikai.reference.substring(0, 15)}...'
                                    : mulikai.reference
                                : _isTamil ? 'குறிப்பு இல்லை' : 'No reference',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _confirmDelete(MulikaiEntry mulikai) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            const Icon(Icons.warning, color: Colors.red, size: 28),
            const SizedBox(width: 10),
            Text(
              _isTamil ? 'நீக்குவதை உறுதி செய்க' : 'Confirm Delete',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ),
        content: Text(
          _isTamil 
              ? 'நீங்கள் "${mulikai.name}" ஐ நிரந்தரமாக நீக்க விரும்புகிறீர்களா?'
              : 'Are you sure you want to permanently delete "${mulikai.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_isTamil ? 'இல்லை' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteMulikai(mulikai);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(_isTamil ? 'நீக்கு' : 'Delete'),
          ),
        ],
      ),
    );
  }
  
  Future<void> _deleteMulikai(MulikaiEntry mulikai) async {
    try {
      // Delete image from storage if exists
      if (mulikai.imageUrl.isNotEmpty) {
        try {
          final ref = FirebaseStorage.instance.refFromURL(mulikai.imageUrl);
          await ref.delete();
        } catch (e) {
          print('Error deleting image: $e');
        }
      }
      
      // Delete document from Firestore
      await _firestore.collection('tamil_mulikai').doc(mulikai.id).delete();
      
      // Refresh list
      _fetchMulikaiData();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isTamil ? 'மூலிகை நீக்கப்பட்டது' : 'Herb deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('Error deleting mulikai: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isTamil ? 'நீக்குவதில் பிழை: $e' : 'Error deleting: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  void _navigateToAddMulikai() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddMulikaiPage(isTamil: _isTamil),
      ),
    ).then((_) {
      _fetchMulikaiData();
    });
  }
  
  void _navigateToEditMulikai(MulikaiEntry mulikai) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditMulikaiPage(mulikai: mulikai, isTamil: _isTamil),
      ),
    ).then((_) {
      _fetchMulikaiData();
    });
  }
  
  void _navigateToMulikaiDetails(MulikaiEntry mulikai) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MulikaiDetailsPage(mulikai: mulikai, isTamil: _isTamil),
      ),
    );
  }
  
  void _navigateToMyPosts() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MyPostsPage(isTamil: _isTamil),
      ),
    ).then((_) {
      _fetchMulikaiData();
    });
  }
}

// My Posts Page
class MyPostsPage extends StatefulWidget {
  final bool isTamil;
  
  const MyPostsPage({super.key, required this.isTamil});
  
  @override
  State<MyPostsPage> createState() => _MyPostsPageState();
}

class _MyPostsPageState extends State<MyPostsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  List<MulikaiEntry> _myPosts = [];
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _fetchMyPosts();
  }
  
  Future<void> _fetchMyPosts() async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) return;
      
      QuerySnapshot querySnapshot = await _firestore
          .collection('tamil_mulikai')
          .where('userId', isEqualTo: currentUserId)
          .orderBy('createdAt', descending: true)
          .get();
      
      List<MulikaiEntry> myPosts = [];
      
      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        myPosts.add(MulikaiEntry(
          id: doc.id,
          name: data['name'] ?? '',
          title: data['title'] ?? '',
          details: data['details'] ?? '',
          author: data['author'] ?? '',
          reference: data['reference'] ?? '',
          imageUrl: data['imageUrl'] ?? '',
          createdAt: data['createdAt'] ?? Timestamp.now(),
          userId: data['userId'] ?? '',
        ));
      }
      
      setState(() {
        _myPosts = myPosts;
        _isLoading = false;
      });
    } catch (e) {
      print('Error fetching my posts: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.isTamil ? 'எனது பதிவுகள்' : 'My Posts',
          style: const TextStyle(
            fontFamily: 'HindMadurai',
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.lightGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE8F5E9),
              Colors.white,
            ],
          ),
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.lightGreen),
              )
            : _myPosts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.post_add,
                          size: 80,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.isTamil ? 'இதுவரை பதிவுகள் எதுவும் இல்லை' : 'No posts yet',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                            fontFamily: 'HindMadurai',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.isTamil ? 'புதிய மூலிகையைச் சேர்க்கவும்' : 'Add a new herb to get started',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                            fontFamily: 'HindMadurai',
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _myPosts.length,
                    itemBuilder: (context, index) {
                      final mulikai = _myPosts[index];
                      return _buildMyPostCard(mulikai, index);
                    },
                  ),
      ),
    );
  }
  
  Widget _buildMyPostCard(MulikaiEntry mulikai, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.lightGreen.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _navigateToMulikaiDetails(mulikai),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section with Action Buttons
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    child: mulikai.imageUrl.isNotEmpty
                        ? Image.network(
                            mulikai.imageUrl,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 180,
                                width: double.infinity,
                                color: Colors.lightGreen.shade100,
                                child: const Icon(
                                  Icons.eco,
                                  size: 60,
                                  color: Colors.lightGreen,
                                ),
                              );
                            },
                          )
                        : Container(
                            height: 180,
                            width: double.infinity,
                            color: Colors.lightGreen.shade100,
                            child: const Icon(
                              Icons.eco,
                              size: 60,
                              color: Colors.lightGreen,
                            ),
                          ),
                  ),
                  // Action Buttons
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.9),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.edit, color: Colors.white, size: 20),
                            onPressed: () => _navigateToEditMulikai(mulikai),
                            tooltip: widget.isTamil ? 'திருத்து' : 'Edit',
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.9),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.white, size: 20),
                            onPressed: () => _confirmDelete(mulikai),
                            tooltip: widget.isTamil ? 'நீக்கு' : 'Delete',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              // Content Section
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name and Title
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            mulikai.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E3A8A),
                              fontFamily: 'HindMadurai',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.lightGreen.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            mulikai.title,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.lightGreen.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Details Preview
                    Text(
                      mulikai.details.length > 100
                          ? '${mulikai.details.substring(0, 100)}...'
                          : mulikai.details,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        height: 1.4,
                        fontFamily: 'HindMadurai',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Creation Date
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${mulikai.createdAt.toDate().day}/${mulikai.createdAt.toDate().month}/${mulikai.createdAt.toDate().year}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _confirmDelete(MulikaiEntry mulikai) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            const Icon(Icons.warning, color: Colors.red, size: 28),
            const SizedBox(width: 10),
            Text(
              widget.isTamil ? 'நீக்குவதை உறுதி செய்க' : 'Confirm Delete',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ),
        content: Text(
          widget.isTamil 
              ? 'நீங்கள் "${mulikai.name}" ஐ நிரந்தரமாக நீக்க விரும்புகிறீர்களா?'
              : 'Are you sure you want to permanently delete "${mulikai.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.isTamil ? 'இல்லை' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteMulikai(mulikai);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(widget.isTamil ? 'நீக்கு' : 'Delete'),
          ),
        ],
      ),
    );
  }
  
  Future<void> _deleteMulikai(MulikaiEntry mulikai) async {
    try {
      // Delete image from storage if exists
      if (mulikai.imageUrl.isNotEmpty) {
        try {
          final ref = FirebaseStorage.instance.refFromURL(mulikai.imageUrl);
          await ref.delete();
        } catch (e) {
          print('Error deleting image: $e');
        }
      }
      
      // Delete document from Firestore
      await _firestore.collection('tamil_mulikai').doc(mulikai.id).delete();
      
      // Refresh list
      _fetchMyPosts();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTamil ? 'மூலிகை நீக்கப்பட்டது' : 'Herb deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('Error deleting mulikai: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTamil ? 'நீக்குவதில் பிழை: $e' : 'Error deleting: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  void _navigateToEditMulikai(MulikaiEntry mulikai) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditMulikaiPage(mulikai: mulikai, isTamil: widget.isTamil),
      ),
    ).then((_) {
      _fetchMyPosts();
    });
  }
  
  void _navigateToMulikaiDetails(MulikaiEntry mulikai) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MulikaiDetailsPage(mulikai: mulikai, isTamil: widget.isTamil),
      ),
    );
  }
}

// Edit Mulikai Page
class EditMulikaiPage extends StatefulWidget {
  final MulikaiEntry mulikai;
  final bool isTamil;
  
  const EditMulikaiPage({super.key, required this.mulikai, required this.isTamil});
  
  @override
  State<EditMulikaiPage> createState() => _EditMulikaiPageState();
}

class _EditMulikaiPageState extends State<EditMulikaiPage> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ImagePicker _imagePicker = ImagePicker();
  
  late TextEditingController _nameController;
  late TextEditingController _titleController;
  late TextEditingController _detailsController;
  late TextEditingController _referenceController;
  
  File? _selectedImage;
  bool _isUploading = false;
  String _author = '';
  bool _imageChanged = false;
  
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.mulikai.name);
    _titleController = TextEditingController(text: widget.mulikai.title);
    _detailsController = TextEditingController(text: widget.mulikai.details);
    _referenceController = TextEditingController(text: widget.mulikai.reference);
    _author = _auth.currentUser?.displayName ?? 'பயனர்';
  }
  
  Future<void> _pickImage() async {
    final XFile? pickedImage = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    
    if (pickedImage != null) {
      setState(() {
        _selectedImage = File(pickedImage.path);
        _imageChanged = true;
      });
    }
  }
  
  Future<String?> _uploadImage() async {
    if (_selectedImage == null) return widget.mulikai.imageUrl;
    
    try {
      // Delete old image if exists
      if (widget.mulikai.imageUrl.isNotEmpty) {
        try {
          final ref = FirebaseStorage.instance.refFromURL(widget.mulikai.imageUrl);
          await ref.delete();
        } catch (e) {
          print('Error deleting old image: $e');
        }
      }
      
      // Upload new image
      final ref = _storage
          .ref()
          .child('mulikai_images')
          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
      
      final uploadTask = await ref.putFile(_selectedImage!);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }
  
  Future<void> _updateMulikai() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isUploading = true;
    });
    
    try {
      // Upload image if changed
      String? imageUrl = await _uploadImage();
      
      // Update in Firestore
      await _firestore.collection('tamil_mulikai').doc(widget.mulikai.id).update({
        'name': _nameController.text.trim(),
        'title': _titleController.text.trim(),
        'details': _detailsController.text.trim(),
        'author': _author,
        'reference': _referenceController.text.trim(),
        'imageUrl': imageUrl ?? widget.mulikai.imageUrl,
        'updatedAt': Timestamp.now(),
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTamil ? 'மூலிகை வெற்றிகரமாகப் புதுப்பிக்கப்பட்டது!' : 'Herb updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pop(context);
    } catch (e) {
      print('Error updating mulikai: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTamil ? 'புதுப்பிப்பதில் பிழை: $e' : 'Error updating: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.isTamil ? 'மூலிகையைத் திருத்து' : 'Edit Herb',
          style: const TextStyle(
            fontFamily: 'HindMadurai',
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.lightGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE8F5E9),
              Colors.white,
            ],
          ),
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Upload Section
                FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.lightGreen.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _selectedImage != null
                        ? Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.file(
                                  _selectedImage!,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 10,
                                right: 10,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedImage = null;
                                      _imageChanged = false;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : widget.mulikai.imageUrl.isNotEmpty
                            ? Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Image.network(
                                      widget.mulikai.imageUrl,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 10,
                                    right: 10,
                                    child: GestureDetector(
                                      onTap: _pickImage,
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.withOpacity(0.9),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : GestureDetector(
                                onTap: _pickImage,
                                child: Container(
                                  width: double.infinity,
                                  height: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.lightGreen.shade50,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Colors.lightGreen.shade200,
                                      width: 2,
                                      style: BorderStyle.solid,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.add_photo_alternate,
                                        size: 50,
                                        color: Colors.lightGreen.shade400,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        widget.isTamil ? 'படத்தை மாற்றவும்' : 'Change Image',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.lightGreen.shade700,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'HindMadurai',
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        widget.isTamil ? 'படத்தைத் தேர்ந்தெடுக்க தட்டவும்' : 'Tap to select image',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                          fontFamily: 'HindMadurai',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Name Field
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 100),
                  child: TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: widget.isTamil ? 'மூலிகை பெயர்' : 'Herb Name',
                      labelStyle: TextStyle(
                        color: Colors.lightGreen.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      hintText: widget.isTamil ? 'மூலிகையின் பெயரை உள்ளிடவும்' : 'Enter herb name',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.eco,
                        color: Colors.lightGreen.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.lightGreen.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.lightGreen,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return widget.isTamil ? 'மூலிகை பெயரை உள்ளிடவும்' : 'Please enter herb name';
                      }
                      return null;
                    },
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Title Field
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 200),
                  child: TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: widget.isTamil ? 'மூலிகை தலைப்பு' : 'Herb Title',
                      labelStyle: TextStyle(
                        color: Colors.lightGreen.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      hintText: widget.isTamil ? 'மூலிகையின் தலைப்பை உள்ளிடவும்' : 'Enter herb title',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.title,
                        color: Colors.lightGreen.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.lightGreen.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.lightGreen,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return widget.isTamil ? 'மூலிகை தலைப்பை உள்ளிடவும்' : 'Please enter herb title';
                      }
                      return null;
                    },
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Details Field
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 300),
                  child: TextFormField(
                    controller: _detailsController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: widget.isTamil ? 'மூலிகை விவரங்கள்' : 'Herb Details',
                      labelStyle: TextStyle(
                        color: Colors.lightGreen.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      hintText: widget.isTamil ? 'மூலிகையின் விவரங்களை உள்ளிடவும்' : 'Enter herb details',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.description,
                        color: Colors.lightGreen.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.lightGreen.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.lightGreen,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return widget.isTamil ? 'மூலிகை விவரங்களை உள்ளிடவும்' : 'Please enter herb details';
                      }
                      return null;
                    },
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Author Field (Read-only)
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 400),
                  child: TextFormField(
                    initialValue: _author,
                    enabled: false,
                    decoration: InputDecoration(
                      labelText: widget.isTamil ? 'ஆசிரியர்' : 'Author',
                      labelStyle: TextStyle(
                        color: Colors.lightGreen.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.person,
                        color: Colors.lightGreen.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.lightGreen.shade300,
                        ),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey.shade300,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Reference Field
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 500),
                  child: TextFormField(
                    controller: _referenceController,
                    decoration: InputDecoration(
                      labelText: widget.isTamil ? 'குறிப்பு' : 'Reference',
                      labelStyle: TextStyle(
                        color: Colors.lightGreen.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      hintText: widget.isTamil ? 'குறிப்பை உள்ளிடவும் (விரும்பினால்)' : 'Enter reference (optional)',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.book,
                        color: Colors.lightGreen.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.lightGreen.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.lightGreen,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Update Button
                FadeInUp(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 600),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isUploading ? null : _updateMulikai,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.lightGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 5,
                      ),
                      child: _isUploading
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(widget.isTamil ? 'புதுப்பிக்கிறது...' : 'Updating...'),
                              ],
                            )
                          : Text(
                              widget.isTamil ? 'மூலிகையைப் புதுப்பிக்கவும்' : 'Update Herb',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'HindMadurai',
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// Add Mulikai Page
class AddMulikaiPage extends StatefulWidget {
  final bool isTamil;
  
  const AddMulikaiPage({super.key, required this.isTamil});
  
  @override
  State<AddMulikaiPage> createState() => _AddMulikaiPageState();
}

class _AddMulikaiPageState extends State<AddMulikaiPage> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ImagePicker _imagePicker = ImagePicker();
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();
  
  File? _selectedImage;
  bool _isUploading = false;
  String _author = '';
  
  @override
  void initState() {
    super.initState();
    _author = _auth.currentUser?.displayName ?? 'பயனர்';
  }
  
  Future<void> _pickImage() async {
    final XFile? pickedImage = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    
    if (pickedImage != null) {
      setState(() {
        _selectedImage = File(pickedImage.path);
      });
    }
  }
  
  Future<String?> _uploadImage() async {
    if (_selectedImage == null) return null;
    
    try {
      final ref = _storage
          .ref()
          .child('mulikai_images')
          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
      
      final uploadTask = await ref.putFile(_selectedImage!);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }
  
  Future<void> _addMulikai() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isUploading = true;
    });
    
    try {
      // Upload image if selected
      String? imageUrl = await _uploadImage();
      
      // Add to Firestore
      await _firestore.collection('tamil_mulikai').add({
        'name': _nameController.text.trim(),
        'title': _titleController.text.trim(),
        'details': _detailsController.text.trim(),
        'author': _author,
        'reference': _referenceController.text.trim(),
        'imageUrl': imageUrl ?? '',
        'createdAt': Timestamp.now(),
        'userId': _auth.currentUser?.uid ?? '',
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTamil ? 'மூலிகை வெற்றிகரமாகச் சேர்க்கப்பட்டது!' : 'Herb added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pop(context);
    } catch (e) {
      print('Error adding mulikai: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTamil ? 'சேர்ப்பதில் பிழை: $e' : 'Error adding: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.isTamil ? 'புதிய மூலிகை சேர்க்க' : 'Add New Herb',
          style: const TextStyle(
            fontFamily: 'HindMadurai',
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.lightGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE8F5E9),
              Colors.white,
            ],
          ),
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Upload Section
                FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.lightGreen.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: _selectedImage != null
                          ? Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.file(
                                    _selectedImage!,
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedImage = null;
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Container(
                              width: double.infinity,
                              height: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.lightGreen.shade50,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.lightGreen.shade200,
                                  width: 2,
                                  style: BorderStyle.solid,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate,
                                    size: 50,
                                    color: Colors.lightGreen.shade400,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    widget.isTamil ? 'படத்தைச் சேர்க்க' : 'Add Image',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.lightGreen.shade700,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'HindMadurai',
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    widget.isTamil ? 'படத்தைத் தேர்ந்தெடுக்க தட்டவும்' : 'Tap to select image',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                      fontFamily: 'HindMadurai',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Name Field
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 100),
                  child: TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: widget.isTamil ? 'மூலிகை பெயர்' : 'Herb Name',
                      labelStyle: TextStyle(
                        color: Colors.lightGreen.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      hintText: widget.isTamil ? 'மூலிகையின் பெயரை உள்ளிடவும்' : 'Enter herb name',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.eco,
                        color: Colors.lightGreen.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.lightGreen.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.lightGreen,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return widget.isTamil ? 'மூலிகை பெயரை உள்ளிடவும்' : 'Please enter herb name';
                      }
                      return null;
                    },
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Title Field
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 200),
                  child: TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: widget.isTamil ? 'மூலிகை தலைப்பு' : 'Herb Title',
                      labelStyle: TextStyle(
                        color: Colors.lightGreen.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      hintText: widget.isTamil ? 'மூலிகையின் தலைப்பை உள்ளிடவும்' : 'Enter herb title',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.title,
                        color: Colors.lightGreen.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.lightGreen.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.lightGreen,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return widget.isTamil ? 'மூலிகை தலைப்பை உள்ளிடவும்' : 'Please enter herb title';
                      }
                      return null;
                    },
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Details Field
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 300),
                  child: TextFormField(
                    controller: _detailsController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: widget.isTamil ? 'மூலிகை விவரங்கள்' : 'Herb Details',
                      labelStyle: TextStyle(
                        color: Colors.lightGreen.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      hintText: widget.isTamil ? 'மூலிகையின் விவரங்களை உள்ளிடவும்' : 'Enter herb details',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.description,
                        color: Colors.lightGreen.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.lightGreen.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.lightGreen,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return widget.isTamil ? 'மூலிகை விவரங்களை உள்ளிடவும்' : 'Please enter herb details';
                      }
                      return null;
                    },
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Author Field (Read-only)
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 400),
                  child: TextFormField(
                    initialValue: _author,
                    enabled: false,
                    decoration: InputDecoration(
                      labelText: widget.isTamil ? 'ஆசிரியர்' : 'Author',
                      labelStyle: TextStyle(
                        color: Colors.lightGreen.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.person,
                        color: Colors.lightGreen.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.lightGreen.shade300,
                        ),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey.shade300,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Reference Field
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 500),
                  child: TextFormField(
                    controller: _referenceController,
                    decoration: InputDecoration(
                      labelText: widget.isTamil ? 'குறிப்பு' : 'Reference',
                      labelStyle: TextStyle(
                        color: Colors.lightGreen.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      hintText: widget.isTamil ? 'குறிப்பை உள்ளிடவும் (விரும்பினால்)' : 'Enter reference (optional)',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.book,
                        color: Colors.lightGreen.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.lightGreen.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.lightGreen,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Add Button
                FadeInUp(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 600),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isUploading ? null : _addMulikai,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.lightGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 5,
                      ),
                      child: _isUploading
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(widget.isTamil ? 'சேர்க்கிறது...' : 'Adding...'),
                              ],
                            )
                          : Text(
                              widget.isTamil ? 'மூலிகையைச் சேர்க்கவும்' : 'Add Herb',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'HindMadurai',
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Mulikai Details Page
class MulikaiDetailsPage extends StatelessWidget {
  final MulikaiEntry mulikai;
  final bool isTamil;
  
  const MulikaiDetailsPage({super.key, required this.mulikai, required this.isTamil});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          mulikai.name,
          style: const TextStyle(
            fontFamily: 'HindMadurai',
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.lightGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE8F5E9),
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              FadeInDown(
                duration: const Duration(milliseconds: 600),
                child: Container(
                  width: double.infinity,
                  height: 250,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.lightGreen.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: mulikai.imageUrl.isNotEmpty
                        ? Image.network(
                            mulikai.imageUrl,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: double.infinity,
                                height: double.infinity,
                                color: Colors.lightGreen.shade100,
                                child: const Icon(
                                  Icons.eco,
                                  size: 80,
                                  color: Colors.lightGreen,
                                ),
                              );
                            },
                          )
                        : Container(
                            width: double.infinity,
                            height: double.infinity,
                            color: Colors.lightGreen.shade100,
                            child: const Icon(
                              Icons.eco,
                              size: 80,
                              color: Colors.lightGreen,
                            ),
                          ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Title Section
              FadeInLeft(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 100),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.lightGreen.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isTamil ? 'தலைப்பு' : 'Title',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.lightGreen.shade700,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'HindMadurai',
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        mulikai.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A8A),
                          fontFamily: 'HindMadurai',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Details Section
              FadeInLeft(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 200),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.lightGreen.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isTamil ? 'விவரங்கள்' : 'Details',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.lightGreen.shade700,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'HindMadurai',
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        mulikai.details,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                          height: 1.5,
                          fontFamily: 'HindMadurai',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Author Section
              FadeInLeft(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 300),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.lightGreen.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.person,
                        color: Colors.lightGreen.shade700,
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isTamil ? 'ஆசிரியர்' : 'Author',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.lightGreen.shade700,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'HindMadurai',
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            mulikai.author,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF333333),
                              fontFamily: 'HindMadurai',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Reference Section
              FadeInLeft(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 400),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.lightGreen.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.book,
                        color: Colors.lightGreen.shade700,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTamil ? 'குறிப்பு' : 'Reference',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.lightGreen.shade700,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'HindMadurai',
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              mulikai.reference.isNotEmpty
                                  ? mulikai.reference
                                  : isTamil ? 'குறிப்பு இல்லை' : 'No reference',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF333333),
                                fontFamily: 'HindMadurai',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Date Section
              FadeInLeft(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 500),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.lightGreen.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: Colors.lightGreen.shade700,
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isTamil ? 'உருவாக்கப்பட்ட தேதி' : 'Created Date',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.lightGreen.shade700,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'HindMadurai',
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${mulikai.createdAt.toDate().day}/${mulikai.createdAt.toDate().month}/${mulikai.createdAt.toDate().year}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF333333),
                              fontFamily: 'HindMadurai',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// Data Model
class MulikaiEntry {
  final String id;
  final String name;
  final String title;
  final String details;
  final String author;
  final String reference;
  final String imageUrl;
  final Timestamp createdAt;
  final String userId;
  
  MulikaiEntry({
    required this.id,
    required this.name,
    required this.title,
    required this.details,
    required this.author,
    required this.reference,
    required this.imageUrl,
    required this.createdAt,
    required this.userId,
  });
}