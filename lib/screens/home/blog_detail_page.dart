import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../models/blog_post.dart';
import '../../constants/blue_theme.dart';

class BlogDetailPage extends StatefulWidget {
  final BlogPost post;

  const BlogDetailPage({super.key, required this.post});

  @override
  State<BlogDetailPage> createState() => _BlogDetailPageState();
}

class _BlogDetailPageState extends State<BlogDetailPage> {
  late BlogPost _post;
  bool _isLiked = false;
  bool _isBookmarked = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final ScrollController _scrollController = ScrollController();
  bool _showTitle = false;

  @override
  void initState() {
    super.initState();
    _post = widget.post;
    _incrementViewCount();
    _checkIfLiked();
    _checkIfBookmarked();
    
    _scrollController.addListener(() {
      if (_scrollController.offset > 200 && !_showTitle) {
        setState(() => _showTitle = true);
      } else if (_scrollController.offset <= 200 && _showTitle) {
        setState(() => _showTitle = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _incrementViewCount() async {
    try {
      final postRef = _database.child('posts/${_post.id}');
      await postRef.child('viewCount').set(ServerValue.increment(1));
    } catch (e) {
      print('Error incrementing view count: $e');
    }
  }

  Future<void> _checkIfLiked() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    try {
      final likeRef = _database.child('likes/${_post.id}/$userId');
      final snapshot = await likeRef.get();
      if (mounted) {
        setState(() => _isLiked = snapshot.exists);
      }
    } catch (e) {
      print('Error checking like status: $e');
    }
  }

  Future<void> _checkIfBookmarked() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    try {
      final bookmarkRef = _database.child('bookmarks/$userId/${_post.id}');
      final snapshot = await bookmarkRef.get();
      if (mounted) {
        setState(() => _isBookmarked = snapshot.exists);
      }
    } catch (e) {
      print('Error checking bookmark status: $e');
    }
  }

  Future<void> _toggleLike() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      _showSnackBar('உள்நுழைய வேண்டும்', isError: true);
      return;
    }

    try {
      final likeRef = _database.child('likes/${_post.id}/$userId');
      final postRef = _database.child('posts/${_post.id}/likeCount');

      if (_isLiked) {
        await likeRef.remove();
        await postRef.set(ServerValue.increment(-1));
        setState(() {
          _isLiked = false;
          _post = _post.copyWith(likesCount: _post.likeCount - 1);
        });
      } else {
        await likeRef.set(true);
        await postRef.set(ServerValue.increment(1));
        setState(() {
          _isLiked = true;
          _post = _post.copyWith(likesCount: _post.likeCount + 1);
        });
      }
    } catch (e) {
      _showSnackBar('பிழை ஏற்பட்டது', isError: true);
    }
  }

  Future<void> _toggleBookmark() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      _showSnackBar('உள்நுழைய வேண்டும்', isError: true);
      return;
    }

    try {
      final bookmarkRef = _database.child('bookmarks/$userId/${_post.id}');

      if (_isBookmarked) {
        await bookmarkRef.remove();
        setState(() => _isBookmarked = false);
        _showSnackBar('புத்தகக்குறியிலிருந்து அகற்றப்பட்டது');
      } else {
        await bookmarkRef.set({
          'postId': _post.id,
          'timestamp': ServerValue.timestamp,
        });
        setState(() => _isBookmarked = true);
        _showSnackBar('புத்தகக்குறியில் சேர்க்கப்பட்டது');
      }
    } catch (e) {
      _showSnackBar('பிழை ஏற்பட்டது', isError: true);
    }
  }

  void _sharePost() {
    _showSnackBar('பகிர்தல் செயல்பாடு விரைவில் வரும்');
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : BlueTheme.lightBlue,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'ஜனவரி', 'பிப்ரவரி', 'மார்ச்', 'ஏப்ரல்', 'மே', 'ஜூன்',
      'ஜூலை', 'ஆகஸ்ட்', 'செப்டம்பர்', 'அக்டோபர்', 'நவம்பர்', 'டிசம்பர்'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _getReadingTime(String content) {
    final wordCount = content.split(' ').length;
    final minutes = (wordCount / 200).ceil();
    return '$minutes நிமிட வாசிப்பு';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            expandedHeight: _post.coverImageUrl != null ? 300 : 120,
            floating: false,
            pinned: true,
            backgroundColor: BlueTheme.primaryBlue,
            flexibleSpace: FlexibleSpaceBar(
              title: _showTitle
                  ? Text(
                      _post.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  : null,
              background: _post.coverImageUrl != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          _post.coverImageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(color: BlueTheme.primaryBlue),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.7),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [BlueTheme.gradientStart, BlueTheme.gradientEnd],
                        ),
                      ),
                    ),
            ),
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(
                    _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: Colors.white,
                  ),
                  onPressed: _toggleBookmark,
                ),
              ),
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.share, color: Colors.white),
                  onPressed: _sharePost,
                ),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: FadeInUp(
              duration: const Duration(milliseconds: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: BlueTheme.lightBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _post.category,
                            style: TextStyle(
                              color: BlueTheme.primaryBlue,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          _getReadingTime(_post.content),
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      _post.title,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        height: 1.3,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [BlueTheme.lightBlue, BlueTheme.primaryBlue],
                            ),
                          ),
                          child: (_post.authorProfileImageUrl != null &&
                                  _post.authorProfileImageUrl!.isNotEmpty)
                              ? ClipOval(
                                  child: Image.network(
                                    _post.authorProfileImageUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Icon(Icons.person, color: Colors.white),
                                  ),
                                )
                              : const Icon(Icons.person, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _post.authorName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                _formatDate(_post.createdAt),
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: BlueTheme.backgroundBlue,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(Icons.visibility, '${_post.viewCount}', 'பார்வைகள்'),
                        Container(width: 1, height: 30, color: Colors.grey[300]),
                        _buildStatItem(Icons.favorite, '${_post.likeCount}', 'விருப்பங்கள்'),
                        Container(width: 1, height: 30, color: Colors.grey[300]),
                        _buildStatItem(Icons.comment, '${_post.commentCount}', 'கருத்துகள்'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      _post.content,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[800],
                        height: 1.8,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  if (_post.tags.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _post.tags.map((tag) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: BlueTheme.lightBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: BlueTheme.lightBlue.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            '#$tag',
                            style: TextStyle(
                              color: BlueTheme.primaryBlue,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )).toList(),
                      ),
                    ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildActionButton(
                icon: _isLiked ? Icons.favorite : Icons.favorite_border,
                label: 'விருப்பம்',
                count: _post.likeCount,
                isActive: _isLiked,
                onTap: _toggleLike,
              ),
              _buildActionButton(
                icon: Icons.comment_outlined,
                label: 'கருத்து',
                count: _post.commentCount,
                isActive: false,
                onTap: () => _showSnackBar('கருத்துகள் விரைவில் வரும்'),
              ),
              _buildActionButton(
                icon: Icons.share_outlined,
                label: 'பகிர்',
                count: null,
                isActive: false,
                onTap: _sharePost,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String count, String label) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: BlueTheme.primaryBlue),
            const SizedBox(width: 4),
            Text(
              count,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required int? count,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? Colors.red : Colors.grey[700],
              size: 24,
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: isActive ? Colors.red : Colors.grey[700],
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    '($count)',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}