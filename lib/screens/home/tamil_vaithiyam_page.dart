import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'upload_video.dart';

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

class TamilVaithiyamPage extends StatefulWidget {
  const TamilVaithiyamPage({super.key});

  @override
  State<TamilVaithiyamPage> createState() => _TamilVaithiyamPageState();
}

class _TamilVaithiyamPageState extends State<TamilVaithiyamPage> {
  late YoutubePlayerController _controller;
  final TextEditingController _searchController = TextEditingController();
  
  // Enhanced state variables
  bool _isFullScreen = false;
  String _selectedLanguage = 'tamil';
  String _searchFilter = '';
  String _sortBy = 'name';
  bool _isPlayerReady = false;

  // Enhanced video data structure with multi-language support
  final List<Map<String, dynamic>> _videos = [
    {
      "id": "q00kM1udogE",
      "link": "https://youtu.be/q00kM1udogE",
      "duration": "5:30",
      "views": "1.2K",
      "uploadDate": "2024-01-15",
      "category": "general",
      "labels": {
        "tamil": "இயற்கை மருத்துவம் - தலைவலி",
        "english": "Natural Medicine - Headache",
        "hindi": "प्राकृतिक चिकित्सा - सिरदर्द",
        "telugu": "సహజ వైద్యం - తలనొప్పి",
        "malayalam": "പ്രകൃതി വൈദ്യം - തലവേദന",
        "kannada": "ನೈಸರ್ಗಿಕ ಔಷಧ - ತಲೆನೋವು",
        "spanish": "Medicina Natural - Dolor de Cabeza",
        "french": "Médecine Naturelle - Mal de Tête",
        "german": "Naturmedizin - Kopfschmerzen",
        "japanese": "自然医学 - 頭痛",
        "korean": "자연 의학 - 두통",
        "chinese": "自然医学 - 头痛",
        "arabic": "الطب الطبيعي - صداع",
      },
      "captions": {
        "tamil": "தலைவலிக்கு இயற்கை மருத்துவம் பற்றிய முழுமையான வழிகாட்டி",
        "english": "Complete guide to natural remedy for headache",
        "hindi": "सिरदर्द के लिए प्राकृतिक उपचार की पूर्ण गाइड",
      }
    },
    {
      "id": "ALuKhV-oCQM",
      "link": "https://youtu.be/ALuKhV-oCQM",
      "duration": "8:45",
      "views": "2.5K",
      "uploadDate": "2024-01-20",
      "category": "herbs",
      "labels": {
        "tamil": "மூலிகை மருத்துவம் - காய்ச்சல்",
        "english": "Herbal Medicine - Fever",
        "hindi": "हर्बल दवा - बुखार",
        "telugu": "మూలికా వైద్యం - వేడుమి",
        "malayalam": "സസ്യ വൈദ്യം - പനി",
        "kannada": "ಗಿಡಮೂಲಿಕೆ ಔಷಧ - ಜ್ವರ",
        "spanish": "Medicina Herbal - Fiebre",
        "french": "Médecine à Base de Plantes - Fièvre",
        "german": "Kräutermedizin - Fieber",
        "japanese": "ハーブ医学 - 発熱",
        "korean": "한방 의학 - 열",
        "chinese": "草药医学 - 发烧",
        "arabic": "طب الأعشاب - حمى",
      },
      "captions": {
        "tamil": "காய்ச்சலுக்கு மூலிகை மருத்துவம் செய்வது எப்படி",
        "english": "How to use herbal treatment for fever",
        "hindi": "बुखार के लिए हर्बल इलाज कैसे करें",
      }
    },
    {
      "id": "xyz123abc",
      "link": "https://youtu.be/xyz123abc",
      "duration": "12:20",
      "views": "5.8K",
      "uploadDate": "2024-02-01",
      "category": "diet",
      "labels": {
        "tamil": "உணவு மருத்துவம் - செரிமானம்",
        "english": "Food Medicine - Digestion",
        "hindi": "आहार चिकित्सा - पाचन",
        "telugu": "ఆహార వైద్యం - జీర్ణక్రియ",
        "malayalam": "ആഹാര വൈദ്യം - ദഹനം",
        "kannada": "ಆಹಾರ ಔಷಧ - ಜೀರ್ಣಕ್ರಿಯೆ",
        "spanish": "Medicina Alimentaria - Digestión",
        "french": "Médecine Alimentaire - Digestion",
        "german": "Lebensmittelmedizin - Verdauung",
        "japanese": "食品医学 - 消化",
        "korean": "식품 의학 - 소화",
        "chinese": "食物医学 - 消化",
        "arabic": "طب الغذاء - الهضم",
      },
      "captions": {
        "tamil": "செரிமானத்திற்கு உணவு மருத்துவம் பற்றிய தகவல்கள்",
        "english": "Information about food medicine for digestion",
        "hindi": "पाचन के लिए आहार चिकित्सा की जानकारी",
      }
    },
  ];

  // Language options
  final Map<String, String> _languageOptions = {
    'tamil': 'தமிழ்',
    'english': 'English',
    'hindi': 'हिंदी',
    'telugu': 'తెలుగు',
    'malayalam': 'മലയാളം',
    'kannada': 'ಕನ್ನಡ',
    'spanish': 'Español',
    'french': 'Français',
    'german': 'Deutsch',
    'japanese': '日本語',
    'korean': '한국어',
    'chinese': '中文',
    'arabic': 'العربية',
  };

  List<Map<String, dynamic>> _filteredVideos = [];
  Map<String, dynamic>? _currentVideo;

  @override
  void initState() {
    super.initState();
    _filteredVideos = List.from(_videos);
    _currentVideo = _filteredVideos.isNotEmpty ? _filteredVideos[0] : null;
    _initializePlayer();
  }

  void _initializePlayer() {
    if (_currentVideo == null) return;
    
    _controller = YoutubePlayerController(
      initialVideoId: _currentVideo!["id"],
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
        enableCaption: true,
        loop: false,
        hideControls: false,
        controlsVisibleAtStart: true,
        forceHD: false,
        disableDragSeek: false,
        showLiveFullscreenButton: true,
      ),
    )..addListener(_listener);
  }

  void _listener() {
    if (_controller.value.isReady && !_isPlayerReady) {
      setState(() {
        _isPlayerReady = true;
      });
    }
    
    // Handle fullscreen state changes from the player
    if (_controller.value.isFullScreen != _isFullScreen) {
      setState(() {
        _isFullScreen = _controller.value.isFullScreen;
      });
      _updateSystemUI();
    }
  }

  void _updateSystemUI() {
    if (_isFullScreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
  }

  // Enhanced search functionality
  void _searchVideos(String query) {
    setState(() {
      _searchFilter = query;
      _filterVideos();
    });
  }

  void _filterVideos() {
    setState(() {
      _filteredVideos = _videos.where((video) {
        final labels = video["labels"] as Map<String, String>;
        return labels.values.any((label) => 
          label.toLowerCase().contains(_searchFilter.toLowerCase()));
      }).toList();

      // Apply sorting
      _sortVideos();

      // Don't auto-load video if search is empty or no results
      if (_filteredVideos.isNotEmpty && _searchFilter.isNotEmpty && _currentVideo == null) {
        _loadVideo(_filteredVideos[0]);
      }
    });
  }

  void _sortVideos() {
    switch (_sortBy) {
      case 'name':
        _filteredVideos.sort((a, b) {
          final aLabel = a["labels"][_selectedLanguage] ?? a["labels"]["tamil"];
          final bLabel = b["labels"][_selectedLanguage] ?? b["labels"]["tamil"];
          return aLabel.compareTo(bLabel);
        });
        break;
      case 'duration':
        _filteredVideos.sort((a, b) => 
          _parseDuration(a["duration"]).compareTo(_parseDuration(b["duration"])));
        break;
      case 'date':
        _filteredVideos.sort((a, b) => 
          DateTime.parse(b["uploadDate"]).compareTo(DateTime.parse(a["uploadDate"])));
        break;
      case 'views':
        _filteredVideos.sort((a, b) => 
          _parseViews(b["views"]).compareTo(_parseViews(a["views"])));
        break;
    }
  }

  int _parseDuration(String duration) {
    final parts = duration.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  double _parseViews(String views) {
    final cleanViews = views.replaceAll('K', '000').replaceAll('M', '000000');
    return double.parse(cleanViews.replaceAll(',', ''));
  }

  void _loadVideo(Map<String, dynamic> video) {
    final videoId = video["id"];
    if (videoId != null && videoId != _currentVideo?["id"]) {
      setState(() {
        _isPlayerReady = false;
        _currentVideo = video;
      });
      _controller.load(videoId);
    }
  }

  void _toggleFullScreen() {
    if (_isFullScreen) {
      _controller.toggleFullScreenMode();
    } else {
      _controller.toggleFullScreenMode();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_listener);
    _controller.dispose();
    _searchController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  String _formatDate(String dateString) {
    final date = DateTime.parse(dateString);
    final now = DateTime.now();
    final difference = now.difference(date).inDays;
    
    if (difference == 0) return "Today";
    if (difference == 1) return "Yesterday";
    if (difference < 7) return "$difference days ago";
    if (difference < 30) return "${(difference / 7).floor()} weeks ago";
    if (difference < 365) return "${(difference / 30).floor()} months ago";
    return "${(difference / 365).floor()} years ago";
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _controller,
        showVideoProgressIndicator: true,
        progressIndicatorColor: BlueTheme.lightBlue,
        progressColors: const ProgressBarColors(
          playedColor: Colors.blue,
          handleColor: Colors.blueAccent,
        ),
        onReady: () {
          debugPrint("Video ready: ${_currentVideo?['labels']['english']}");
        },
        onEnded: (metadata) {
          debugPrint("Video ended");
        },
      ),
      builder: (context, player) {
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
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _languageOptions[_selectedLanguage]! + " வைத்தியம்",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    centerTitle: true,
                  ),
                  actions: [
                    FadeInRight(
                      duration: const Duration(milliseconds: 600),
                      child: PopupMenuButton<String>(
                        icon: const Icon(Icons.language, color: Colors.white),
                        tooltip: 'Change Language',
                        onSelected: (String language) {
                          setState(() {
                            _selectedLanguage = language;
                            _filterVideos();
                          });
                        },
                        itemBuilder: (BuildContext context) {
                          return _languageOptions.entries.map((entry) {
                            return PopupMenuItem<String>(
                              value: entry.key,
                              child: Row(
                                children: [
                                  if (_selectedLanguage == entry.key)
                                    Icon(Icons.check, size: 20, color: BlueTheme.primaryBlue),
                                  if (_selectedLanguage == entry.key)
                                    const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      entry.value,
                                      style: TextStyle(
                                        fontWeight: _selectedLanguage == entry.key 
                                            ? FontWeight.bold 
                                            : FontWeight.normal,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList();
                        },
                      ),
                    ),
                  ],
                ),
                
                // Search and Filter Section
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      FadeInUp(
                        duration: const Duration(milliseconds: 600),
                        child: _buildSearchSection(),
                      ),
                      const SizedBox(height: 24),
                      
                      // Video Player Section
                      if (_currentVideo != null)
                        FadeInUp(
                          delay: const Duration(milliseconds: 200),
                          duration: const Duration(milliseconds: 600),
                          child: _buildVideoPlayerSection(player),
                        ),
                      
                      const SizedBox(height: 24),
                      
                      // Video List Section
                      FadeInUp(
                        delay: const Duration(milliseconds: 400),
                        duration: const Duration(milliseconds: 600),
                        child: _buildVideoListSection(),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FadeInUp(
            delay: const Duration(milliseconds: 800),
            duration: const Duration(milliseconds: 600),
            child: FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const VideoUploadPage()),
                );
              },
              backgroundColor: BlueTheme.primaryBlue,
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, BlueTheme.cardBlue],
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
                child: const Icon(Icons.search, color: BlueTheme.primaryBlue),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'வீடியோக்களைத் தேடுங்கள்',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.darkBlue,
                  ),
                  overflow: TextOverflow.ellipsis,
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
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: "Search videos...",
                hintText: "Enter keywords",
                prefixIcon: const Icon(Icons.search, color: BlueTheme.lightBlue),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _searchVideos('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              ),
              onChanged: _searchVideos,
            ),
          ),
          const SizedBox(height: 16),
          // Sort dropdown only (removed caption toggle)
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
            child: DropdownButtonFormField<String>(
              value: _sortBy,
              decoration: InputDecoration(
                labelText: "Sort by",
                prefixIcon: const Icon(Icons.sort, size: 20, color: BlueTheme.lightBlue),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'name',
                  child: Text('Name'),
                ),
                DropdownMenuItem(
                  value: 'date',
                  child: Text('Upload Date'),
                ),
                DropdownMenuItem(
                  value: 'duration',
                  child: Text('Duration'),
                ),
                DropdownMenuItem(
                  value: 'views',
                  child: Text('Views'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _sortBy = value!;
                  _sortVideos();
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayerSection(Widget player) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, BlueTheme.cardBlue],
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
          Container(
            padding: const EdgeInsets.all(20),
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
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.play_circle_filled, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _currentVideo!["labels"][_selectedLanguage] ?? 
                    _currentVideo!["labels"]["tamil"],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Stack(
            children: [
              player,
              // Fullscreen button overlay
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.fullscreen,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: _toggleFullScreen,
                    tooltip: 'Fullscreen',
                  ),
                ),
              ),
            ],
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: BlueTheme.lightBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.remove_red_eye, size: 16, color: BlueTheme.primaryBlue),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "${_currentVideo!["views"]} views",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: BlueTheme.darkBlue,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: BlueTheme.lightBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.calendar_today, size: 16, color: BlueTheme.primaryBlue),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDate(_currentVideo!["uploadDate"]),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: BlueTheme.darkBlue,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: BlueTheme.lightBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.timer, size: 16, color: BlueTheme.primaryBlue),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _currentVideo!["duration"],
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: BlueTheme.darkBlue,
                      ),
                    ),
                  ],
                ),
                // Always show captions (removed conditional check)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: BlueTheme.cardBlue,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: BlueTheme.lightBlue.withOpacity(0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline, size: 20, color: BlueTheme.primaryBlue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _currentVideo!["captions"][_selectedLanguage] ?? 
                            _currentVideo!["captions"]["tamil"],
                            style: const TextStyle(
                              color: BlueTheme.darkBlue,
                              fontSize: 14,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoListSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, BlueTheme.cardBlue],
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
                child: const Icon(Icons.video_library, color: BlueTheme.primaryBlue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Videos (${_filteredVideos.length})",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.darkBlue,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_searchFilter.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: BlueTheme.lightBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.search, size: 16, color: BlueTheme.primaryBlue),
                      const SizedBox(width: 4),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 100),
                        child: Text(
                          _searchFilter,
                          style: const TextStyle(
                            fontSize: 12,
                            color: BlueTheme.primaryBlue,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          _searchVideos('');
                        },
                        child: const Icon(
                          Icons.close,
                          size: 16,
                          color: BlueTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _filteredVideos.isEmpty
              ? Container(
                  height: 200,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.video_library_outlined,
                          size: 80,
                          color: BlueTheme.lightBlue.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "No videos found",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: BlueTheme.primaryBlue,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Try adjusting your search terms",
                          style: TextStyle(
                            fontSize: 14,
                            color: BlueTheme.lightBlue,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            _searchController.clear();
                            _searchVideos('');
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text("Show All Videos"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: BlueTheme.primaryBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _filteredVideos.length,
                  itemBuilder: (context, index) {
                    return _buildVideoListItem(_filteredVideos[index], index);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildVideoListItem(Map<String, dynamic> video, int index) {
    final isCurrentVideo = _currentVideo?["id"] == video["id"];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isCurrentVideo ? BlueTheme.cardBlue : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: isCurrentVideo 
            ? Border.all(color: BlueTheme.lightBlue, width: 2)
            : null,
      ),
      child: InkWell(
        onTap: () => _loadVideo(video),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      YoutubePlayer.getThumbnail(videoId: video["id"]),
                      width: 120,
                      height: 68,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 120,
                          height: 68,
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.video_library, size: 32),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        video["duration"],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  if (isCurrentVideo)
                    Positioned(
                      top: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: BlueTheme.lightBlue,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.play_arrow,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              // Video Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video["labels"][_selectedLanguage] ?? video["labels"]["tamil"],
                      style: TextStyle(
                        fontWeight: isCurrentVideo ? FontWeight.bold : FontWeight.w600,
                        color: isCurrentVideo ? BlueTheme.darkBlue : Colors.black87,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: BlueTheme.lightBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(Icons.remove_red_eye, size: 12, color: BlueTheme.primaryBlue),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          video["views"],
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: BlueTheme.lightBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(Icons.calendar_today, size: 12, color: BlueTheme.primaryBlue),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _formatDate(video["uploadDate"]),
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (_selectedLanguage != 'tamil' && _selectedLanguage != 'english')
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          video["labels"]["english"],
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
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
}