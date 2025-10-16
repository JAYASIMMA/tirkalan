import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:intl/intl.dart';
import 'dart:io';

class DiscussionRoomPage extends StatefulWidget {
  const DiscussionRoomPage({super.key});

  @override
  State<DiscussionRoomPage> createState() => _DiscussionRoomPageState();
}

class _DiscussionRoomPageState extends State<DiscussionRoomPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _imagePicker = ImagePicker();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  List<DiscussionPost> _posts = [];
  bool _isLoading = true;
  String _searchQuery = '';
  bool _isTamil = true;
  String _selectedCategory = 'all';
  
  final List<String> _categories = [
    'all',
    'general',
    'technical',
    'project',
    'career',
    'resources',
    'other'
  ];
  
  // Language translations
  final Map<String, String> _translations = {
    'app_title': 'விவாத அறை',
    'app_subtitle': 'Discussion Room',
    'search_hint': 'விவாதங்களைத் தேடவும்...',
    'search_hint_en': 'Search discussions...',
    'no_data': 'இதுவரை விவாதங்கள் எதுவும் இல்லை',
    'no_data_en': 'No discussions yet',
    'add_hint': 'புதிய விவாதத்தைச் சேர்க்க + பொத்தானைப் பயன்படுத்தவும்',
    'add_hint_en': 'Use + button to add new discussion',
    'add_post': 'விவாதம் சேர்க்க',
    'add_post_en': 'Add Discussion',
    'my_posts': 'எனது விவாதங்கள்',
    'my_posts_en': 'My Discussions',
    'language': 'மொழி',
    'language_en': 'Language',
    'category': 'வகை',
    'category_en': 'Category',
    'general': 'பொது',
    'general_en': 'General',
    'technical': 'தொழில்நுட்பம்',
    'technical_en': 'Technical',
    'project': 'திட்டம்',
    'project_en': 'Project',
    'career': 'வாழ்க்கை',
    'career_en': 'Career',
    'resources': 'வளங்கள்',
    'resources_en': 'Resources',
    'other': 'மற்றவை',
    'other_en': 'Other',
    'all': 'அனைத்தும்',
    'views': 'பார்வைகள்',
    'views_en': 'Views',
    'like': 'விரும்பம்',
    'like_en': 'Like',
    'comments': 'கருத்துகள்',
    'comments_en': 'Comments',
    'title': 'தலைப்பு',
    'title_en': 'Title',
    'description': 'விளக்கம்',
    'description_en': 'Description',
    'author': 'ஆசிரியர்',
    'author_en': 'Author',
    'created_at': 'உருவாக்கப்பட்டது',
    'created_at_en': 'Created at',
    'edit': 'திருத்து',
    'edit_en': 'Edit',
    'delete': 'நீக்கு',
    'delete_en': 'Delete',
    'cancel': 'இல்லை',
    'cancel_en': 'Cancel',
    'confirm_delete': 'நீக்குவதை உறுதி செய்க',
    'confirm_delete_en': 'Confirm Delete',
    'delete_message': 'நீங்கள் இந்த விவாதத்தை நிரந்தரமாக நீக்க விரும்புகிறீர்களா?',
    'delete_message_en': 'Are you sure you want to permanently delete this discussion?',
    'discussion_updated': 'விவாதம் வெற்றிகரமாகப் புதுப்பிக்கப்பட்டது!',
    'discussion_updated_en': 'Discussion updated successfully!',
    'discussion_added': 'விவாதம் வெற்றிகரமாகச் சேர்க்கப்பட்டது!',
    'discussion_added_en': 'Discussion added successfully!',
    'discussion_deleted': 'விவாதம் நீக்கப்பட்டது',
    'discussion_deleted_en': 'Discussion deleted successfully',
    'error_saving': 'சேமிப்பதில் பிழை',
    'error_saving_en': 'Error saving',
    'error_deleting': 'நீக்குவதில் பிழை',
    'error_deleting_en': 'Error deleting',
    'error_fetching': 'தரவைப் பெறுவதில் பிழை',
    'error_fetching_en': 'Error fetching data',
    'add_discussion': 'புதிய விவாதம் சேர்க்க',
    'add_discussion_en': 'Add New Discussion',
    'edit_discussion': 'விவாதத்தைத் திருத்து',
    'edit_discussion_en': 'Edit Discussion',
    'discussion_details': 'விவாத விவரங்கள்',
    'discussion_details_en': 'Discussion Details',
    'save_discussion': 'விவாதத்தைச் சேமிக்கவும்',
    'save_discussion_en': 'Save Discussion',
    'update_discussion': 'விவாதத்தைப் புதுப்பிக்கவும்',
    'update_discussion_en': 'Update Discussion',
    'saving': 'சேமிக்கிறது...',
    'saving_en': 'Saving...',
    'updating': 'புதுப்பிக்கிறது...',
    'updating_en': 'Updating...',
    'add_image': 'படத்தைச் சேர்க்கவும்',
    'add_image_en': 'Add Image',
    'change_image': 'படத்தை மாற்றவும்',
    'change_image_en': 'Change Image',
    'tap_to_select': 'படத்தைத் தேர்ந்தெடுக்க தட்டவும்',
    'tap_to_select_en': 'Tap to select image',
    'enter_title': 'விவாதத்தின் தலைப்பை உள்ளிடவும்',
    'enter_title_en': 'Enter discussion title',
    'enter_description': 'விவாதத்தின் விளக்கத்தை உள்ளிடவும்',
    'enter_description_en': 'Enter discussion description',
    'please_enter_title': 'விவாத தலைப்பை உள்ளிடவும்',
    'please_enter_title_en': 'Please enter discussion title',
    'please_enter_description': 'விவாத விளக்கத்தை உள்ளிடவும்',
    'please_enter_description_en': 'Please enter discussion description',
    'my_discussions': 'எனது விவாதங்கள்',
    'my_discussions_en': 'My Discussions',
    'no_discussions_yet': 'இதுவரை விவாதங்கள் எதுவும் இல்லை',
    'no_discussions_yet_en': 'No discussions yet',
    'add_new_discussion': 'புதிய விவாதத்தைச் சேர்க்கவும்',
    'add_new_discussion_en': 'Add a new discussion to get started',
    'view_discussion': 'விவாதத்தைப் பார்க்க',
    'view_discussion_en': 'View Discussion',
    'add_comment': 'கருத்து சேர்க்க',
    'add_comment_en': 'Add Comment',
    'enter_comment': 'உங்கள் கருத்தை இங்கே எழுதவும்...',
    'enter_comment_en': 'Write your comment here...',
    'submit_comment': 'கருத்தைச் சமர்ப்பிக்கவும்',
    'submit_comment_en': 'Submit Comment',
    'comment_added': 'கருத்து சேர்க்கப்பட்டது',
    'comment_added_en': 'Comment added',
    'reply': 'பதிலளி',
    'reply_en': 'Reply',
    'replies': 'பதில்கள்',
    'replies_en': 'Replies',
  };
  
  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }
  
  Future<void> _fetchPosts() async {
    try {
      QuerySnapshot querySnapshot = await _firestore
          .collection('discussion_room')
          .orderBy('createdAt', descending: true)
          .get();
      
      List<DiscussionPost> posts = [];
      
      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        posts.add(DiscussionPost(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          category: data['category'] ?? 'other',
          author: data['author'] ?? '',
          imageUrl: data['imageUrl'] ?? '',
          createdAt: data['createdAt'] ?? Timestamp.now(),
          userId: data['userId'] ?? '',
          likes: List<String>.from(data['likes'] ?? []),
          views: data['views'] ?? 0,
          comments: List<Map<String, dynamic>>.from(data['comments'] ?? []),
        ));
      }
      
      setState(() {
        _posts = posts;
        _isLoading = false;
      });
    } catch (e) {
      print('Error fetching posts: $e');
      setState(() {
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isTamil ? _translations['error_fetching']! : _translations['error_fetching_en']!),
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
  
  List<DiscussionPost> get _filteredPosts {
    List<DiscussionPost> filtered = _posts;
    
    // Filter by category
    if (_selectedCategory != 'all') {
      filtered = filtered.where((post) => post.category == _selectedCategory).toList();
    }
    
    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((post) =>
          post.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          post.description.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    
    return filtered;
  }
  
  String _formatDateTime(Timestamp timestamp) {
    final dateTime = timestamp.toDate();
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return _isTamil 
          ? '${difference.inDays} நாட்களுக்கு முன்பு'
          : '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return _isTamil 
          ? '${difference.inHours} மணிநேரத்திற்கு முன்பு'
          : '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return _isTamil 
          ? '${difference.inMinutes} நிமிடங்களுக்கு முன்பு'
          : '${difference.inMinutes} minutes ago';
    } else {
      return _isTamil ? 'இப்போது' : 'Just now';
    }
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
          // Add Post Button
          FloatingActionButton.extended(
            onPressed: () => _navigateToAddPost(),
            backgroundColor: Colors.cyan,
            icon: const Icon(Icons.add, color: Colors.white),
            label: Text(
              _isTamil ? _translations['add_post']! : _translations['add_post_en']!,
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
              Color(0xFFE0F7FA),
              Colors.white,
              Color(0xFFE1F5FE),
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
                        Colors.cyan.shade400,
                        Colors.cyan.shade600,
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
                                Icons.forum,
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
            
            // Category Filter
            SliverToBoxAdapter(
              child: FadeIn(
                duration: const Duration(milliseconds: 800),
                delay: const Duration(milliseconds: 200),
                child: Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = _selectedCategory == category;
                      
                      return Container(
                        margin: const EdgeInsets.only(right: 10),
                        child: FilterChip(
                          label: Text(
                            _isTamil ? _translations[category] ?? category : category,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.cyan,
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
                          selectedColor: Colors.cyan,
                          checkmarkColor: Colors.white,
                          side: BorderSide(
                            color: Colors.cyan.withOpacity(0.3),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            
            // Search Bar
            SliverToBoxAdapter(
              child: FadeIn(
                duration: const Duration(milliseconds: 800),
                delay: const Duration(milliseconds: 300),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.cyan.withOpacity(0.2),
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
                        prefixIcon: const Icon(Icons.search, color: Colors.cyan),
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
            
            // Posts List
            _isLoading
                ? const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Colors.cyan,
                      ),
                    ),
                  )
                : _filteredPosts.isEmpty
                    ? SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.forum_outlined,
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
                              final post = _filteredPosts[index];
                              return FadeInUp(
                                delay: Duration(milliseconds: 100 * index),
                                duration: const Duration(milliseconds: 600),
                                child: _buildPostCard(post, index),
                              );
                            },
                            childCount: _filteredPosts.length,
                          ),
                        ),
                      ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildPostCard(DiscussionPost post, int index) {
    final canEdit = _isAdmin() || _isAuthor(post.author);
    final canDelete = _isAdmin();
    final isLiked = post.likes.contains(_auth.currentUser?.uid);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _navigateToPostDetails(post),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Image and Actions
              Stack(
                children: [
                  // Image Section
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    child: post.imageUrl.isNotEmpty
                        ? Image.network(
                            post.imageUrl,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 180,
                                width: double.infinity,
                                color: Colors.cyan.shade100,
                                child: const Icon(
                                  Icons.forum,
                                  size: 60,
                                  color: Colors.cyan,
                                ),
                              );
                            },
                          )
                        : Container(
                            height: 180,
                            width: double.infinity,
                            color: Colors.cyan.shade100,
                            child: const Icon(
                              Icons.forum,
                              size: 60,
                              color: Colors.cyan,
                            ),
                          ),
                  ),
                  
                  // Category Badge
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.cyan.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _isTamil ? _translations[post.category] ?? post.category : post.category.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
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
                                onPressed: () => _navigateToEditPost(post),
                                tooltip: _isTamil ? _translations['edit']! : _translations['edit_en']!,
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
                                onPressed: () => _confirmDelete(post),
                                tooltip: _isTamil ? _translations['delete']! : _translations['delete_en']!,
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
                    // Title
                    Text(
                      post.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                        fontFamily: 'HindMadurai',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Description Preview
                    Text(
                      post.description.length > 150
                          ? '${post.description.substring(0, 150)}...'
                          : post.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        height: 1.4,
                        fontFamily: 'HindMadurai',
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Stats and Author
                    Row(
                      children: [
                        // Author
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                Icons.person,
                                size: 16,
                                color: Colors.grey.shade500,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  post.author,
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
                        ),
                        
                        // Likes
                        GestureDetector(
                          onTap: () => _toggleLike(post),
                          child: Row(
                            children: [
                              Icon(
                                isLiked ? Icons.favorite : Icons.favorite_border,
                                size: 16,
                                color: isLiked ? Colors.red : Colors.grey.shade500,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${post.likes.length}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(width: 12),
                        
                        // Comments
                        Row(
                          children: [
                            Icon(
                              Icons.comment,
                              size: 16,
                              color: Colors.grey.shade500,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${post.comments.length}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(width: 12),
                        
                        // Views
                        Row(
                          children: [
                            Icon(
                              Icons.visibility,
                              size: 16,
                              color: Colors.grey.shade500,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${post.views}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Time
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDateTime(post.createdAt),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                            fontStyle: FontStyle.italic,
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
  
  Future<void> _toggleLike(DiscussionPost post) async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) return;
      
      final postRef = _firestore.collection('discussion_room').doc(post.id);
      
      if (post.likes.contains(currentUserId)) {
        await postRef.update({
          'likes': FieldValue.arrayRemove([currentUserId])
        });
      } else {
        await postRef.update({
          'likes': FieldValue.arrayUnion([currentUserId])
        });
      }
      
      _fetchPosts();
    } catch (e) {
      print('Error toggling like: $e');
    }
  }
  
  void _confirmDelete(DiscussionPost post) {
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
              _isTamil ? _translations['confirm_delete']! : _translations['confirm_delete_en']!,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ),
        content: Text(
          _isTamil ? _translations['delete_message']! : _translations['delete_message_en']!,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_isTamil ? _translations['cancel']! : _translations['cancel_en']!),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deletePost(post);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(_isTamil ? _translations['delete']! : _translations['delete_en']!),
          ),
        ],
      ),
    );
  }
  
  Future<void> _deletePost(DiscussionPost post) async {
    try {
      // Delete image from storage if exists
      if (post.imageUrl.isNotEmpty) {
        try {
          final ref = FirebaseStorage.instance.refFromURL(post.imageUrl);
          await ref.delete();
        } catch (e) {
          print('Error deleting image: $e');
        }
      }
      
      // Delete document from Firestore
      await _firestore.collection('discussion_room').doc(post.id).delete();
      
      // Refresh list
      _fetchPosts();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isTamil ? _translations['discussion_deleted']! : _translations['discussion_deleted_en']!),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('Error deleting post: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isTamil ? _translations['error_deleting']! : _translations['error_deleting_en']!),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  void _navigateToAddPost() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddDiscussionPostPage(isTamil: _isTamil),
      ),
    ).then((_) {
      _fetchPosts();
    });
  }
  
  void _navigateToEditPost(DiscussionPost post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditDiscussionPostPage(post: post, isTamil: _isTamil),
      ),
    ).then((_) {
      _fetchPosts();
    });
  }
  
  void _navigateToPostDetails(DiscussionPost post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DiscussionPostDetailsPage(post: post, isTamil: _isTamil),
      ),
    ).then((_) {
      _fetchPosts();
    });
  }
  
  void _navigateToMyPosts() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MyDiscussionPostsPage(isTamil: _isTamil),
      ),
    ).then((_) {
      _fetchPosts();
    });
  }
}

// Add Discussion Post Page
class AddDiscussionPostPage extends StatefulWidget {
  final bool isTamil;
  
  const AddDiscussionPostPage({super.key, required this.isTamil});
  
  @override
  State<AddDiscussionPostPage> createState() => _AddDiscussionPostPageState();
}

class _AddDiscussionPostPageState extends State<AddDiscussionPostPage> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ImagePicker _imagePicker = ImagePicker();
  
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  
  File? _selectedImage;
  bool _isUploading = false;
  String _author = '';
  String _selectedCategory = 'general';
  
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
          .child('discussion_posts')
          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
      
      final uploadTask = await ref.putFile(_selectedImage!);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }
  
  Future<void> _savePost() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isUploading = true;
    });
    
    try {
      // Upload image if selected
      String? imageUrl = await _uploadImage();
      
      // Save to Firestore
      await _firestore.collection('discussion_room').add({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'category': _selectedCategory,
        'author': _author,
        'imageUrl': imageUrl ?? '',
        'createdAt': Timestamp.now(),
        'userId': _auth.currentUser?.uid,
        'likes': [],
        'views': 0,
        'comments': [],
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTamil ? 'விவாதம் வெற்றிகரமாகச் சேர்க்கப்பட்டது!' : 'Discussion added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pop(context);
    } catch (e) {
      print('Error saving post: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTamil ? 'சேமிப்பதில் பிழை: $e' : 'Error saving: $e'),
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
    final categories = ['general', 'technical', 'project', 'career', 'resources', 'other'];
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.isTamil ? 'புதிய விவாதம் சேர்க்க' : 'Add New Discussion',
          style: const TextStyle(
            fontFamily: 'HindMadurai',
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE0F7FA),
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
                          color: Colors.cyan.withOpacity(0.2),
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
                        : GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              width: double.infinity,
                              height: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.cyan.shade50,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.cyan.shade200,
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
                                    color: Colors.cyan.shade400,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    widget.isTamil ? 'படத்தைச் சேர்க்கவும்' : 'Add Image',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.cyan.shade700,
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
                
                // Category Selection
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isTamil ? 'வகை' : 'Category',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.cyan.shade700,
                          fontFamily: 'HindMadurai',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.cyan.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedCategory,
                            isExpanded: true,
                            items: categories.map((category) {
                              return DropdownMenuItem(
                                value: category,
                                child: Text(
                                  widget.isTamil ? _getTamilCategory(category) : category.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'HindMadurai',
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedCategory = value!;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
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
                      labelText: widget.isTamil ? 'விவாத தலைப்பு' : 'Discussion Title',
                      labelStyle: TextStyle(
                        color: Colors.cyan.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      hintText: widget.isTamil ? 'விவாதத்தின் தலைப்பை உள்ளிடவும்' : 'Enter discussion title',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.title,
                        color: Colors.cyan.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.cyan.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.cyan,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return widget.isTamil ? 'விவாத தலைப்பை உள்ளிடவும்' : 'Please enter discussion title';
                      }
                      return null;
                    },
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Description Field
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 300),
                  child: TextFormField(
                    controller: _descriptionController,
                    maxLines: 8,
                    decoration: InputDecoration(
                      labelText: widget.isTamil ? 'விவாத விளக்கம்' : 'Discussion Description',
                      labelStyle: TextStyle(
                        color: Colors.cyan.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      hintText: widget.isTamil ? 'விவாதத்தின் விளக்கத்தை உள்ளிடவும்' : 'Enter discussion description',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.description,
                        color: Colors.cyan.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.cyan.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.cyan,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return widget.isTamil ? 'விவாத விளக்கத்தை உள்ளிடவும்' : 'Please enter discussion description';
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
                        color: Colors.cyan.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.person,
                        color: Colors.cyan.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.cyan.shade300,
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
                
                const SizedBox(height: 30),
                
                // Submit Button
                FadeInUp(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 600),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isUploading ? null : _savePost,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyan,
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
                                Text(widget.isTamil ? 'சேமிக்கிறது...' : 'Saving...'),
                              ],
                            )
                          : Text(
                              widget.isTamil ? 'விவாதத்தைச் சேமிக்கவும்' : 'Save Discussion',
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
  
  String _getTamilCategory(String category) {
    switch (category) {
      case 'general': return 'பொது';
      case 'technical': return 'தொழில்நுட்பம்';
      case 'project': return 'திட்டம்';
      case 'career': return 'வாழ்க்கை';
      case 'resources': return 'வளங்கள்';
      case 'other': return 'மற்றவை';
      default: return category;
    }
  }
}

// Discussion Post Details Page
class DiscussionPostDetailsPage extends StatefulWidget {
  final DiscussionPost post;
  final bool isTamil;
  
  const DiscussionPostDetailsPage({super.key, required this.post, required this.isTamil});
  
  @override
  State<DiscussionPostDetailsPage> createState() => _DiscussionPostDetailsPageState();
}

class _DiscussionPostDetailsPageState extends State<DiscussionPostDetailsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _commentController = TextEditingController();
  
  bool _isLiked = false;
  int _views = 0;
  List<Map<String, dynamic>> _comments = [];
  
  @override
  void initState() {
    super.initState();
    _isLiked = widget.post.likes.contains(_auth.currentUser?.uid);
    _views = widget.post.views;
    _comments = List.from(widget.post.comments);
    _incrementViews();
  }
  
  Future<void> _incrementViews() async {
    try {
      await _firestore.collection('discussion_room').doc(widget.post.id).update({
        'views': FieldValue.increment(1)
      });
      setState(() {
        _views++;
      });
    } catch (e) {
      print('Error incrementing views: $e');
    }
  }
  
  Future<void> _toggleLike() async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) return;
      
      final postRef = _firestore.collection('discussion_room').doc(widget.post.id);
      
      if (_isLiked) {
        await postRef.update({
          'likes': FieldValue.arrayRemove([currentUserId])
        });
        setState(() {
          _isLiked = false;
        });
      } else {
        await postRef.update({
          'likes': FieldValue.arrayUnion([currentUserId])
        });
        setState(() {
          _isLiked = true;
        });
      }
    } catch (e) {
      print('Error toggling like: $e');
    }
  }
  
  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;
    
    try {
      final currentUserId = _auth.currentUser?.uid;
      final currentUserName = _auth.currentUser?.displayName ?? 'Anonymous';
      
      await _firestore.collection('discussion_room').doc(widget.post.id).update({
        'comments': FieldValue.arrayUnion([{
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'text': _commentController.text.trim(),
          'author': currentUserName,
          'userId': currentUserId,
          'createdAt': Timestamp.now(),
          'likes': [],
          'replies': [],
        }])
      });
      
      setState(() {
        _comments.add({
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'text': _commentController.text.trim(),
          'author': currentUserName,
          'userId': currentUserId,
          'createdAt': Timestamp.now(),
          'likes': [],
          'replies': [],
        });
      });
      
      _commentController.clear();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTamil ? 'கருத்து சேர்க்கப்பட்டது' : 'Comment added'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('Error adding comment: $e');
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.isTamil ? 'விவாத விவரங்கள்' : 'Discussion Details',
          style: const TextStyle(
            fontFamily: 'HindMadurai',
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE0F7FA),
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              FadeInDown(
                duration: const Duration(milliseconds: 600),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: widget.post.imageUrl.isNotEmpty
                      ? Image.network(
                          widget.post.imageUrl,
                          width: double.infinity,
                          height: 250,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: double.infinity,
                              height: 250,
                              color: Colors.cyan.shade100,
                              child: const Icon(
                                Icons.forum,
                                size: 80,
                                color: Colors.cyan,
                              ),
                            );
                          },
                        )
                      : Container(
                          width: double.infinity,
                          height: 250,
                          color: Colors.cyan.shade100,
                          child: const Icon(
                            Icons.forum,
                            size: 80,
                            color: Colors.cyan,
                          ),
                        ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Category Badge
              FadeInLeft(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 100),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.cyan.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.isTamil ? _getTamilCategory(widget.post.category) : widget.post.category.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Title
              FadeInLeft(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 200),
                child: Text(
                  widget.post.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A8A),
                    fontFamily: 'HindMadurai',
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Description
              FadeInLeft(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 300),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyan.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    widget.post.description,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      height: 1.5,
                      fontFamily: 'HindMadurai',
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Stats and Actions
              FadeInLeft(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 400),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyan.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // Like Button
                      GestureDetector(
                        onTap: _toggleLike,
                        child: Column(
                          children: [
                            Icon(
                              _isLiked ? Icons.favorite : Icons.favorite_border,
                              size: 30,
                              color: _isLiked ? Colors.red : Colors.grey.shade600,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.post.likes.length + (_isLiked ? 1 : 0)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              widget.isTamil ? 'விரும்பம்' : 'Likes',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Comments Count
                      Column(
                        children: [
                          const Icon(
                            Icons.comment,
                            size: 30,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_comments.length}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            widget.isTamil ? 'கருத்துகள்' : 'Comments',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                      
                      // Views Count
                      Column(
                        children: [
                          const Icon(
                            Icons.visibility,
                            size: 30,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$_views',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            widget.isTamil ? 'பார்வைகள்' : 'Views',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Author Info
              FadeInLeft(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 500),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyan.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.cyan.shade100,
                        child: Icon(
                          Icons.person,
                          color: Colors.cyan,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.isTamil ? 'ஆசிரியர்' : 'Author',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Text(
                              widget.post.author,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${widget.post.createdAt.toDate().day}/${widget.post.createdAt.toDate().month}/${widget.post.createdAt.toDate().year}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Add Comment Section
              FadeInUp(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 600),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyan.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isTamil ? 'கருத்து சேர்க்க' : 'Add Comment',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A8A),
                          fontFamily: 'HindMadurai',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _commentController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: widget.isTamil ? 'உங்கள் கருத்தை இங்கே எழுதவும்...' : 'Write your comment here...',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade500,
                            fontFamily: 'HindMadurai',
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.cyan.shade300,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.cyan,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: _addComment,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.cyan,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            widget.isTamil ? 'கருத்தைச் சமர்ப்பிக்கவும்' : 'Submit Comment',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontFamily: 'HindMadurai',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Comments Section
              if (_comments.isNotEmpty) ...[
                Text(
                  widget.isTamil ? 'கருத்துகள்' : 'Comments',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A8A),
                    fontFamily: 'HindMadurai',
                  ),
                ),
                const SizedBox(height: 16),
                ...List.generate(_comments.length, (index) {
                  final comment = _comments[index];
                  return FadeInUp(
                    delay: Duration(milliseconds: 100 * (index + 1)),
                    duration: const Duration(milliseconds: 600),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.cyan.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            comment['text'],
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black87,
                              fontFamily: 'HindMadurai',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.cyan.shade100,
                                child: Icon(
                                  Icons.person,
                                  size: 16,
                                  color: Colors.cyan,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  comment['author'],
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              Text(
                                '${(comment['createdAt'] as Timestamp).toDate().day}/${(comment['createdAt'] as Timestamp).toDate().month}/${(comment['createdAt'] as Timestamp).toDate().year}',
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
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
  
  String _getTamilCategory(String category) {
    switch (category) {
      case 'general': return 'பொது';
      case 'technical': return 'தொழில்நுட்பம்';
      case 'project': return 'திட்டம்';
      case 'career': return 'வாழ்க்கை';
      case 'resources': return 'வளங்கள்';
      case 'other': return 'மற்றவை';
      default: return category;
    }
  }
}

// My Discussion Posts Page
class MyDiscussionPostsPage extends StatefulWidget {
  final bool isTamil;
  
  const MyDiscussionPostsPage({super.key, required this.isTamil});
  
  @override
  State<MyDiscussionPostsPage> createState() => _MyDiscussionPostsPageState();
}

class _MyDiscussionPostsPageState extends State<MyDiscussionPostsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  List<DiscussionPost> _myPosts = [];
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
          .collection('discussion_room')
          .where('userId', isEqualTo: currentUserId)
          .orderBy('createdAt', descending: true)
          .get();
      
      List<DiscussionPost> myPosts = [];
      
      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        myPosts.add(DiscussionPost(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          category: data['category'] ?? 'other',
          author: data['author'] ?? '',
          imageUrl: data['imageUrl'] ?? '',
          createdAt: data['createdAt'] ?? Timestamp.now(),
          userId: data['userId'] ?? '',
          likes: List<String>.from(data['likes'] ?? []),
          views: data['views'] ?? 0,
          comments: List<Map<String, dynamic>>.from(data['comments'] ?? []),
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
  
  String _formatDateTime(Timestamp timestamp) {
    final dateTime = timestamp.toDate();
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return widget.isTamil 
          ? '${difference.inDays} நாட்களுக்கு முன்பு'
          : '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return widget.isTamil 
          ? '${difference.inHours} மணிநேரத்திற்கு முன்பு'
          : '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return widget.isTamil 
          ? '${difference.inMinutes} நிமிடங்களுக்கு முன்பு'
          : '${difference.inMinutes} minutes ago';
    } else {
      return widget.isTamil ? 'இப்போது' : 'Just now';
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.isTamil ? 'எனது விவாதங்கள்' : 'My Discussions',
          style: const TextStyle(
            fontFamily: 'HindMadurai',
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE0F7FA),
              Colors.white,
            ],
          ),
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.cyan),
              )
            : _myPosts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.forum_outlined,
                          size: 80,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.isTamil ? 'இதுவரை விவாதங்கள் எதுவும் இல்லை' : 'No discussions yet',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                            fontFamily: 'HindMadurai',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.isTamil ? 'புதிய விவாதத்தைச் சேர்க்கவும்' : 'Add a new discussion to get started',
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
                      final post = _myPosts[index];
                      return _buildMyPostCard(post, index);
                    },
                  ),
      ),
    );
  }
  
  Widget _buildMyPostCard(DiscussionPost post, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _navigateToPostDetails(post),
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
                    child: post.imageUrl.isNotEmpty
                        ? Image.network(
                            post.imageUrl,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 180,
                                width: double.infinity,
                                color: Colors.cyan.shade100,
                                child: const Icon(
                                  Icons.forum,
                                  size: 60,
                                  color: Colors.cyan,
                                ),
                              );
                            },
                          )
                        : Container(
                            height: 180,
                            width: double.infinity,
                            color: Colors.cyan.shade100,
                            child: const Icon(
                              Icons.forum,
                              size: 60,
                              color: Colors.cyan,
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
                            onPressed: () => _navigateToEditPost(post),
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
                            onPressed: () => _confirmDelete(post),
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
                    // Title
                    Text(
                      post.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                        fontFamily: 'HindMadurai',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Description Preview
                    Text(
                      post.description.length > 100
                          ? '${post.description.substring(0, 100)}...'
                          : post.description,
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
                    
                    // Stats
                    Row(
                      children: [
                        Icon(
                          Icons.favorite,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${post.likes.length}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.comment,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${post.comments.length}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.visibility,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${post.views}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Time
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDateTime(post.createdAt),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                            fontStyle: FontStyle.italic,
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
  
  void _confirmDelete(DiscussionPost post) {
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
          widget.isTamil ? 'நீங்கள் இந்த விவாதத்தை நிரந்தரமாக நீக்க விரும்புகிறீர்களா?' : 'Are you sure you want to permanently delete this discussion?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.isTamil ? 'இல்லை' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deletePost(post);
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
  
  Future<void> _deletePost(DiscussionPost post) async {
    try {
      // Delete image from storage if exists
      if (post.imageUrl.isNotEmpty) {
        try {
          final ref = FirebaseStorage.instance.refFromURL(post.imageUrl);
          await ref.delete();
        } catch (e) {
          print('Error deleting image: $e');
        }
      }
      
      // Delete document from Firestore
      await _firestore.collection('discussion_room').doc(post.id).delete();
      
      // Refresh list
      _fetchMyPosts();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTamil ? 'விவாதம் நீக்கப்பட்டது' : 'Discussion deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('Error deleting post: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTamil ? 'நீக்குவதில் பிழை: $e' : 'Error deleting: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  void _navigateToEditPost(DiscussionPost post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditDiscussionPostPage(post: post, isTamil: widget.isTamil),
      ),
    ).then((_) {
      _fetchMyPosts();
    });
  }
  
  void _navigateToPostDetails(DiscussionPost post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DiscussionPostDetailsPage(post: post, isTamil: widget.isTamil),
      ),
    ).then((_) {
      _fetchMyPosts();
    });
  }
}

// Edit Discussion Post Page
class EditDiscussionPostPage extends StatefulWidget {
  final DiscussionPost post;
  final bool isTamil;
  
  const EditDiscussionPostPage({super.key, required this.post, required this.isTamil});
  
  @override
  State<EditDiscussionPostPage> createState() => _EditDiscussionPostPageState();
}

class _EditDiscussionPostPageState extends State<EditDiscussionPostPage> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ImagePicker _imagePicker = ImagePicker();
  
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  
  File? _selectedImage;
  bool _isUploading = false;
  String _author = '';
  String _selectedCategory = 'general';
  bool _imageChanged = false;
  
  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.post.title);
    _descriptionController = TextEditingController(text: widget.post.description);
    _selectedCategory = widget.post.category;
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
    if (_selectedImage == null) return widget.post.imageUrl;
    
    try {
      // Delete old image if exists
      if (widget.post.imageUrl.isNotEmpty) {
        try {
          final ref = FirebaseStorage.instance.refFromURL(widget.post.imageUrl);
          await ref.delete();
        } catch (e) {
          print('Error deleting old image: $e');
        }
      }
      
      // Upload new image
      final ref = _storage
          .ref()
          .child('discussion_posts')
          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
      
      final uploadTask = await ref.putFile(_selectedImage!);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }
  
  Future<void> _updatePost() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isUploading = true;
    });
    
    try {
      // Upload image if changed
      String? imageUrl = await _uploadImage();
      
      // Update in Firestore
      await _firestore.collection('discussion_room').doc(widget.post.id).update({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'category': _selectedCategory,
        'author': _author,
        'imageUrl': imageUrl ?? widget.post.imageUrl,
        'updatedAt': Timestamp.now(),
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTamil ? 'விவாதம் வெற்றிகரமாகப் புதுப்பிக்கப்பட்டது!' : 'Discussion updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pop(context);
    } catch (e) {
      print('Error updating post: $e');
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
    final categories = ['general', 'technical', 'project', 'career', 'resources', 'other'];
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.isTamil ? 'விவாதத்தைத் திருத்து' : 'Edit Discussion',
          style: const TextStyle(
            fontFamily: 'HindMadurai',
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE0F7FA),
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
                          color: Colors.cyan.withOpacity(0.2),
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
                        : widget.post.imageUrl.isNotEmpty
                            ? Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Image.network(
                                      widget.post.imageUrl,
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
                                    color: Colors.cyan.shade50,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Colors.cyan.shade200,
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
                                        color: Colors.cyan.shade400,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        widget.isTamil ? 'படத்தை மாற்றவும்' : 'Change Image',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.cyan.shade700,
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
                
                // Category Selection
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isTamil ? 'வகை' : 'Category',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.cyan.shade700,
                          fontFamily: 'HindMadurai',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.cyan.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedCategory,
                            isExpanded: true,
                            items: categories.map((category) {
                              return DropdownMenuItem(
                                value: category,
                                child: Text(
                                  widget.isTamil ? _getTamilCategory(category) : category.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'HindMadurai',
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedCategory = value!;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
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
                      labelText: widget.isTamil ? 'விவாத தலைப்பு' : 'Discussion Title',
                      labelStyle: TextStyle(
                        color: Colors.cyan.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      hintText: widget.isTamil ? 'விவாதத்தின் தலைப்பை உள்ளிடவும்' : 'Enter discussion title',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.title,
                        color: Colors.cyan.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.cyan.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.cyan,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return widget.isTamil ? 'விவாத தலைப்பை உள்ளிடவும்' : 'Please enter discussion title';
                      }
                      return null;
                    },
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Description Field
                FadeInLeft(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 300),
                  child: TextFormField(
                    controller: _descriptionController,
                    maxLines: 8,
                    decoration: InputDecoration(
                      labelText: widget.isTamil ? 'விவாத விளக்கம்' : 'Discussion Description',
                      labelStyle: TextStyle(
                        color: Colors.cyan.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      hintText: widget.isTamil ? 'விவாதத்தின் விளக்கத்தை உள்ளிடவும்' : 'Enter discussion description',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.description,
                        color: Colors.cyan.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.cyan.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.cyan,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return widget.isTamil ? 'விவாத விளக்கத்தை உள்ளிடவும்' : 'Please enter discussion description';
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
                        color: Colors.cyan.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      prefixIcon: Icon(
                        Icons.person,
                        color: Colors.cyan.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.cyan.shade300,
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
                
                const SizedBox(height: 30),
                
                // Update Button
                FadeInUp(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 600),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isUploading ? null : _updatePost,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyan,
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
                              widget.isTamil ? 'விவாதத்தைப் புதுப்பிக்கவும்' : 'Update Discussion',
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
  
  String _getTamilCategory(String category) {
    switch (category) {
      case 'general': return 'பொது';
      case 'technical': return 'தொழில்நுட்பம்';
      case 'project': return 'திட்டம்';
      case 'career': return 'வாழ்க்கை';
      case 'resources': return 'வளங்கள்';
      case 'other': return 'மற்றவை';
      default: return category;
    }
  }
}

// Data Model
class DiscussionPost {
  final String id;
  final String title;
  final String description;
  final String category;
  final String author;
  final String imageUrl;
  final Timestamp createdAt;
  final String userId;
  final List<String> likes;
  final int views;
  final List<Map<String, dynamic>> comments;
  
  DiscussionPost({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.author,
    required this.imageUrl,
    required this.createdAt,
    required this.userId,
    required this.likes,
    required this.views,
    required this.comments,
  });
}