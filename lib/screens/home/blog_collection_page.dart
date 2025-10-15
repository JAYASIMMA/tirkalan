import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../models/blog_post.dart';
import 'blog_detail_page.dart';
import 'blog_write_page.dart';

class BlueTheme {
  static const Color primaryBlue = Color(0xFF4285F4);
  static const Color lightBlue = Color(0xFF5A9DFF);
  static const Color accentBlue = Color(0xFF6FA8FF);
  static const Color backgroundBlue = Color(0xFFF0F4FF);
  static const Color cardBlue = Color(0xFFE8F1FF);
  static const Color darkBlue = Color(0xFF1976D2);
  static const Color gradientStart = Color(0xFF4285F4);
  static const Color gradientEnd = Color(0xFF1976D2);
}

class BlogCollectionPage extends StatefulWidget {
  const BlogCollectionPage({super.key});

  @override
  State<BlogCollectionPage> createState() => _BlogCollectionPageState();
}

class _BlogCollectionPageState extends State<BlogCollectionPage> with TickerProviderStateMixin {
  late TabController _tabController;
  List<BlogPost> _allPosts = [];
  List<BlogPost> _myPosts = [];
  List<BlogPost> _filteredPosts = [];
  bool _isLoading = false;
  String _selectedCategory = 'அனைத்தும்';
  String _searchQuery = '';
  String _currentView = 'all';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  String? _currentUserId;

  final List<String> _categories = [
    'அனைத்தும்',
    'பொது',
    'தமிழ் இலக்கியம்',
    'இலக்கிய',
    'வரலாறு',
    'கலை',
    'அறிவியல்',
    'தொழில்நுட்பம்',
    'கல்வி',
    'உணவு',
    'பயணம்',
    'வாழ்க்கை'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging || _tabController.index != _tabController.previousIndex) {
        setState(() {
          _currentView = _tabController.index == 0 ? 'all' : 'my';
          _applyFilters();
        });
      }
    });

    _currentUserId = _auth.currentUser?.uid;
    _loadPosts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPosts() async {
    setState(() => _isLoading = true);

    try {
      DatabaseReference postsRef = _database.child('posts');
      DataSnapshot snapshot;

      _currentUserId = _auth.currentUser?.uid;

      if (_currentView == 'all' && _currentUserId == null) {
        snapshot = await postsRef.orderByChild('status').equalTo('published').get();
      } else {
        snapshot = await postsRef.get();
      }

      final List<BlogPost> fetchedPosts = [];
      if (snapshot.exists && snapshot.value != null) {
        final Map<dynamic, dynamic> postsMap = snapshot.value as Map<dynamic, dynamic>;
        postsMap.forEach((key, value) {
          try {
            fetchedPosts.add(BlogPost.fromSnapshot(snapshot.child(key)));
          } catch (e) {
            print("Error parsing blog post $key: $e");
          }
        });
      }

      setState(() {
        _allPosts = fetchedPosts;
        _myPosts = _allPosts.where((post) => post.authorId == _currentUserId).toList();
      });

      _applyFilters();

    } catch (e) {
      print("Error loading posts from Firebase: $e");
      _showSnackBar('கட்டுரைகளை ஏற்றும் பிழை: ${e.toString()}', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    List<BlogPost> sourcePosts = _currentView == 'all' ? _allPosts : _myPosts;
    
    if (_currentView == 'all') {
      sourcePosts = sourcePosts.where((post) => post.status == 'published').toList();
    }

    _filteredPosts = sourcePosts.where((post) {
      if (_selectedCategory != 'அனைத்தும்' && post.category != _selectedCategory) {
        return false;
      }
      
      if (_searchQuery.isNotEmpty) {
        final queryLower = _searchQuery.toLowerCase();
        return post.title.toLowerCase().contains(queryLower) ||
               post.content.toLowerCase().contains(queryLower) ||
               post.authorName.toLowerCase().contains(queryLower) ||
               post.tags.any((tag) => tag.toLowerCase().contains(queryLower));
      }
      
      return true;
    }).toList();

    _filteredPosts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    setState(() {});
  }

  void _openBlogDetail(BlogPost post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlogDetailPage(post: post),
      ),
    );
  }

  void _navigateToBlogWritePage({BlogPost? post}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlogWritePage(
          existingPostId: post?.id,
          existingPostData: post?.toJson(),
        ),
      ),);

    if (result == true) {
      _loadPosts();
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : BlueTheme.lightBlue,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} நிமிடம் முன்பு';
      }
      return '${difference.inHours} மணி நேரம் முன்பு';
    } else if (difference.inDays == 1) {
      return 'நேற்று';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} நாட்கள் முன்பு';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'published':
        return Colors.green;
      case 'draft':
        return Colors.orange;
      case 'archived':
        return Colors.grey;
      default:
        return BlueTheme.lightBlue;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'published':
        return 'வெளியிடப்பட்டது';
      case 'draft':
        return 'வரைவு';
      case 'archived':
        return 'காப்பகம்';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  BlueTheme.gradientStart,
                  BlueTheme.gradientEnd,
                ],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.refresh, color: Colors.white),
                            onPressed: _loadPosts,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      labelColor: BlueTheme.primaryBlue,
                      unselectedLabelColor: Colors.grey[600],
                      labelStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        color: const Color(0xFFE8F1FF),
                      ),
                      tabs: const [
                        Tab(
                          height: 50,
                          text: 'அனைத்து கட்டுரைகள்',
                        ),
                        Tab(
                          height: 50,
                          text: 'எனது கட்டுரைகள்',
                        ),
                      ],
                    ),
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      '${_filteredPosts.length} கட்டுரைகள்\nவலைப்பதிவு தொகுப்பு',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                        _applyFilters();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'கட்டுரைகளை தேடுங்கள்...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = _selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: FilterChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = selected ? category : 'அனைத்தும்';
                              _applyFilters();
                            });
                          },
                          backgroundColor: Colors.grey[100],
                          selectedColor: BlueTheme.lightBlue.withOpacity(0.2),
                          labelStyle: TextStyle(
                            color: isSelected ? BlueTheme.primaryBlue : Colors.grey[600],
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          side: BorderSide(
                            color: isSelected ? BlueTheme.lightBlue : Colors.grey[300]!,
                          ),
                          showCheckmark: false,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(BlueTheme.lightBlue),
                    ),
                  )
                : _filteredPosts.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredPosts.length,
                        itemBuilder: (context, index) {
                          return FadeInUp(
                            delay: Duration(milliseconds: 100 * (index % 5)),
                            duration: const Duration(milliseconds: 600),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _buildBlogCard(_filteredPosts[index]),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: _currentView == 'my' && _currentUserId != null
          ? FloatingActionButton(
              onPressed: () => _navigateToBlogWritePage(),
              backgroundColor: BlueTheme.lightBlue,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _currentView == 'my' ? Icons.edit_note : Icons.article_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 20),
          Text(
            _currentView == 'my' 
                ? 'நீங்கள் இன்னும் எந்த கட்டுரையும் எழுதவில்லை' 
                : 'கட்டுரைகள் எதுவும் கிடைக்கவில்லை',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          if (_currentView == 'my' && _currentUserId == null) ...[
            const SizedBox(height: 10),
            Text(
              'எனது கட்டுரைகளைக் காண உள்நுழையவும்.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[500],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBlogCard(BlogPost post) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _openBlogDetail(post),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [BlueTheme.lightBlue, BlueTheme.primaryBlue],
                        ),
                      ),
                      child: (post.authorProfileImageUrl != null && post.authorProfileImageUrl!.isNotEmpty)
                          ? ClipOval(
                              child: Image.network(
                                post.authorProfileImageUrl!,
                                fit: BoxFit.cover,
                                width: 45,
                                height: 45,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.person, color: Colors.white, size: 22),
                              ),
                            )
                          : const Icon(Icons.person, color: Colors.white, size: 22),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.authorName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            _formatDate(post.createdAt),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    if (_currentView == 'my' || post.status != 'published')
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getStatusColor(post.status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _getStatusColor(post.status).withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          _getStatusLabel(post.status),
                          style: TextStyle(
                            color: _getStatusColor(post.status),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
                
                const SizedBox(height: 16),

                if (post.coverImageUrl != null && post.coverImageUrl!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        post.coverImageUrl!,
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 150,
                            color: Colors.grey[200],
                            alignment: Alignment.center,
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                  : null,
                              valueColor: const AlwaysStoppedAnimation<Color>(BlueTheme.lightBlue),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 150,
                          color: Colors.grey[200],
                          child: const Center(child: Icon(Icons.image_not_supported, color: Colors.grey)),
                        ),
                      ),
                    ),
                  ),
                
                Text(
                  post.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                
                const SizedBox(height: 12),
                
                Text(
                  post.content,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.5,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                
                const SizedBox(height: 16),
                
                if (post.tags.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: post.tags.take(4).map((tag) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: BlueTheme.lightBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '#$tag',
                          style: TextStyle(
                            color: BlueTheme.lightBlue,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )).toList(),
                    ),
                  ),
                
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        post.category,
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    
                    const Spacer(),
                    
                    if (_currentView == 'my' && _currentUserId == post.authorId)
                      IconButton(
                        icon: Icon(
                          Icons.edit,
                          size: 20,
                          color: BlueTheme.lightBlue,
                        ),
                        onPressed: () => _navigateToBlogWritePage(post: post),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}