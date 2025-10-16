import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:carousel_slider/carousel_controller.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'thirukkural_page.dart';
import 'tamil_vaithiyam_page.dart';
import 'education_page.dart';
import 'blog_write_page.dart';
import 'blog_collection_page.dart';
import 'illakkiyam_page.dart';
import 'ai_tools_page.dart';
import 'ocr_scanner_page.dart';
import 'tamil_doc_creator_page.dart';
import 'profile_settings_page.dart';
import '../auth/login_page.dart'; // Import your login page

// New page imports for the four new modules
import 'tamil_games.dart';
import 'tamil_sidhdha_mulikai_page.dart';
import 'developer_community_page.dart';
import 'discussion_room_page.dart';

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

class KuralHomePage extends StatefulWidget {
  const KuralHomePage({super.key});

  @override
  State<KuralHomePage> createState() => _KuralHomePageState();
}

class _KuralHomePageState extends State<KuralHomePage> {
  int _currentCarouselIndex = 0;
  final CarouselSliderController _carouselController = CarouselSliderController();
  bool _isLoggingOut = false;
  
  final List<CarouselItem> _carouselItems = [
    CarouselItem(
      imagePath: 'assets/images/carousel1.jpg',
      title: 'திருக்குறள் பாடம்',
      subtitle: 'தமிழின் சிறந்த நீதி நூல்',
    ),
    CarouselItem(
      imagePath: 'assets/images/carousel2.jpg',
      title: 'தமிழ் மருத்துவம்',
      subtitle: 'இயற்கை முறை சிகிச்சை',
    ),
    CarouselItem(
      imagePath: 'assets/images/carousel3.jpg',
      title: 'சங்க இலக்கியம்',
      subtitle: 'பண்டைய தமிழ் இலக்கியங்கள்',
    ),
    CarouselItem(
      imagePath: 'assets/images/carousel4.jpg',
      title: 'AI தமிழ் கருவிகள்',
      subtitle: 'நவீன தொழில்நுட்பம்',
    ),
  ];

  // Updated logout function that navigates to login page
  Future<void> _handleLogout() async {
    // Prevent multiple logout attempts
    if (_isLoggingOut) return;
    
    try {
      // Show confirmation dialog
      final shouldLogout = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: BlueTheme.lightBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.logout,
                  color: BlueTheme.lightBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'வெளியேறுவதை உறுதி செய்க',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.darkBlue,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'நீங்கள் உறுதியாக வெளியேற விரும்புகிறீர்களா?',
            style: TextStyle(fontSize: 16, color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text(
                'இல்லை',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: BlueTheme.lightBlue,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 2,
              ),
              child: const Text(
                'ஆம், வெளியேறு',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      );
      
      // User cancelled logout
      if (shouldLogout != true) return;
      
      // Set logging out flag
      setState(() {
        _isLoggingOut = true;
      });
      
      // Show loading dialog
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext loadingContext) => PopScope(
          canPop: false,
          child: const Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(BlueTheme.lightBlue),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'வெளியேறுகிறது...',
                      style: TextStyle(
                        fontSize: 16,
                        color: BlueTheme.darkBlue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      
      // Perform logout operations
      try {
        // Sign out from Firebase
        await FirebaseAuth.instance.signOut();
        debugPrint('Firebase signout successful');
      } catch (e) {
        debugPrint('Firebase signout error: $e');
      }
      
      // Clear shared preferences
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        debugPrint('SharedPreferences cleared');
      } catch (e) {
        debugPrint('SharedPreferences clear error: $e');
      }
      
      // Small delay for user feedback
      await Future.delayed(const Duration(milliseconds: 800));
      
      // Close loading dialog
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      
      // Navigate to login page - THIS IS THE KEY CHANGE
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
      
    } catch (e) {
      // Reset flag
      setState(() {
        _isLoggingOut = false;
      });
      
      // Close any open dialogs
      if (mounted) {
        Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
      }
      
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'வெளியேறுவதில் பிழை: ${e.toString()}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
      
      debugPrint('Logout error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<_HomeModule> modules = [
      _HomeModule("திருக்குறள்", Icons.book, const ThirukkuralPage(), Colors.blue.shade100),
      _HomeModule("தமிழ் வைத்தியம்", Icons.healing, const TamilVaithiyamPage(), Colors.green.shade100),
      _HomeModule("கல்வி வளர்ச்சி", Icons.school, const EducationPage(), Colors.orange.shade100),
      _HomeModule("வலைப்பதிவு எழுதுக", Icons.edit_note, const BlogWritePage(), Colors.purple.shade100),
      _HomeModule("வலைப்பதிவு தொகுப்பு", Icons.library_books, const BlogCollectionPage(), Colors.teal.shade100),
      _HomeModule("சங்க இலக்கியம்", Icons.history_edu, const IllakkiyamPage(), Colors.brown.shade100),
      _HomeModule("AI கருவிகள்", Icons.auto_awesome, const AIToolsPage(), Colors.pink.shade100),
      _HomeModule("தமிழ் OCR ஸ்கேனர்", Icons.document_scanner, const OCRScannerPage(), Colors.indigo.shade100),
      _HomeModule("தமிழ் ஆவணம் உருவாக்கம்", Icons.picture_as_pdf, const TamilDocCreatorPage(), Colors.red.shade100),
      _HomeModule("தமிழ் விளையாட்டுகள்", Icons.sports_esports, const TamilGamesPage(), Colors.amber.shade100),
      _HomeModule("சித்த மூலிகை", Icons.eco, const TamilSidhdhaMulikaiPage(), Colors.lightGreen.shade100),
      _HomeModule("டெவலப்பர் சமூகம்", Icons.code, const DeveloperCommunityPage(), Colors.deepPurple.shade100),
      _HomeModule("விவாத அறை", Icons.forum, const DiscussionRoomPage(), Colors.cyan.shade100),
      _HomeModule("சுயவிவர அமைப்புகள்", Icons.settings, const ProfileSettingsPage(), Colors.grey.shade300),
    ];

    return Scaffold(
      body: Container(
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
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              elevation: 0,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        BlueTheme.gradientStart,
                        BlueTheme.gradientEnd,
                      ],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                ),
                title: FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: const AutoSizeText(
                    "முகப்பு",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                    maxLines: 1,
                    minFontSize: 18,
                    maxFontSize: 24,
                  ),
                ),
                centerTitle: true,
              ),
              actions: [
                // Profile Icon Button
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
                      tooltip: 'சுயவிவரம்',
                      onPressed: () => Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) => 
                              const ProfileSettingsPage(),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            const begin = Offset(1.0, 0.0);
                            const end = Offset.zero;
                            const curve = Curves.easeInOutCubic;
                            var tween = Tween(begin: begin, end: end).chain(
                              CurveTween(curve: curve),
                            );
                            return SlideTransition(
                              position: animation.drive(tween),
                              child: child,
                            );
                          },
                          transitionDuration: const Duration(milliseconds: 300),
                        ),
                      ),
                    ),
                  ),
                ),
                // Logout Button
                FadeInRight(
                  duration: const Duration(milliseconds: 800),
                  child: Container(
                    margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: _isLoggingOut 
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.logout, color: Colors.white),
                      tooltip: 'வெளியேறு',
                      onPressed: _isLoggingOut ? null : _handleLogout,
                    ),
                  ),
                ),
              ],
            ),
            
            // Carousel Slider Section
            SliverToBoxAdapter(
              child: FadeIn(
                duration: const Duration(milliseconds: 800),
                delay: const Duration(milliseconds: 200),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  child: Column(
                    children: [
                      CarouselSlider.builder(
                        carouselController: _carouselController,
                        options: CarouselOptions(
                          height: 240,
                          autoPlay: true,
                          autoPlayInterval: const Duration(seconds: 4),
                          autoPlayAnimationDuration: const Duration(milliseconds: 800),
                          enlargeCenterPage: true,
                          viewportFraction: 0.9,
                          aspectRatio: 16/9,
                          initialPage: 0,
                          enableInfiniteScroll: true,
                          onPageChanged: (index, reason) {
                            setState(() {
                              _currentCarouselIndex = index;
                            });
                          },
                        ),
                        itemCount: _carouselItems.length,
                        itemBuilder: (context, index, realIndex) {
                          final item = _carouselItems[index];
                          return _buildCarouselItem(item, index);
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Carousel Indicator Dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: _carouselItems.asMap().entries.map((entry) {
                          return GestureDetector(
                            onTap: () => _carouselController.animateToPage(entry.key),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: _currentCarouselIndex == entry.key ? 24 : 8,
                              height: 8,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                gradient: LinearGradient(
                                  colors: _currentCarouselIndex == entry.key
                                      ? [BlueTheme.lightBlue, BlueTheme.primaryBlue]
                                      : [
                                          BlueTheme.accentBlue.withOpacity(0.3),
                                          BlueTheme.accentBlue.withOpacity(0.3)
                                        ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Grid Content
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.85,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final module = modules[index];
                    return ZoomIn(
                      delay: Duration(milliseconds: 100 * index),
                      duration: const Duration(milliseconds: 600),
                      child: _buildModuleCard(context, module, index),
                    );
                  },
                  childCount: modules.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarouselItem(CarouselItem item, int index) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image
            Image.asset(
              item.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        BlueTheme.lightBlue.withOpacity(0.8),
                        BlueTheme.primaryBlue.withOpacity(0.8),
                      ],
                    ),
                  ),
                  child: const Icon(
                    Icons.image,
                    size: 60,
                    color: Colors.white,
                  ),
                );
              },
            ),
            
            // Gradient Overlay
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
            
            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInUp(
                    duration: const Duration(milliseconds: 600),
                    delay: Duration(milliseconds: 100 * index),
                    child: AutoSizeText(
                      item.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            color: Colors.black,
                            offset: Offset(1, 1),
                            blurRadius: 3,
                          ),
                        ],
                      ),
                      maxLines: 2,
                      minFontSize: 16,
                      maxFontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 6),
                  FadeInUp(
                    duration: const Duration(milliseconds: 600),
                    delay: Duration(milliseconds: 200 * index),
                    child: AutoSizeText(
                      item.subtitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        shadows: [
                          Shadow(
                            color: Colors.black,
                            offset: Offset(1, 1),
                            blurRadius: 3,
                          ),
                        ],
                      ),
                      maxLines: 2,
                      minFontSize: 14,
                      maxFontSize: 16,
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

  Widget _buildModuleCard(BuildContext context, _HomeModule module, int index) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => module.page,
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              const begin = Offset(1.0, 0.0);
              const end = Offset.zero;
              const curve = Curves.easeInOutCubic;
              var tween = Tween(begin: begin, end: end).chain(
                CurveTween(curve: curve),
              );
              return SlideTransition(
                position: animation.drive(tween),
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 300),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              module.backgroundColor.withOpacity(0.3),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: BlueTheme.lightBlue.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: BlueTheme.accentBlue.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            splashColor: BlueTheme.lightBlue.withOpacity(0.1),
            highlightColor: BlueTheme.accentBlue.withOpacity(0.05),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => module.page),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          BlueTheme.lightBlue,
                          BlueTheme.primaryBlue,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: BlueTheme.lightBlue.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      module.icon,
                      size: 36,
                      color: Colors.white,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  AutoSizeText(
                    module.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: BlueTheme.darkBlue,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    minFontSize: 10,
                    maxFontSize: 14,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Container(
                    width: 30,
                    height: 3,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          BlueTheme.accentBlue,
                          BlueTheme.lightBlue,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeModule {
  final String title;
  final IconData icon;
  final Widget page;
  final Color backgroundColor;

  _HomeModule(this.title, this.icon, this.page, this.backgroundColor);
}

class CarouselItem {
  final String imagePath;
  final String title;
  final String subtitle;

  CarouselItem({
    required this.imagePath,
    required this.title,
    required this.subtitle,
  });
}