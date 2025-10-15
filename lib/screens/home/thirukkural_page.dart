import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:share_plus/share_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ThirukkuralPage extends StatefulWidget {
  const ThirukkuralPage({super.key});

  @override
  State<ThirukkuralPage> createState() => _ThirukkuralPageState();
}

class _ThirukkuralPageState extends State<ThirukkuralPage>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _kurals = [];
  List<Map<String, dynamic>> _filteredKurals = [];
  bool _isLoading = true;
  String? _error;
  
  // Search and filter state
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedPaal = 'அனைத்தும்'; // All
  String _sortBy = 'number'; // number, random
  bool _showMeaning = true;
  double _fontSize = 18.0;
  String _fontFamily = 'Kavivanar';
  bool _autoTextSize = false; // Changed default to false
  
  // New filter state for Adhigaram
  String _selectedAdhigaram = 'அனைத்தும்'; // All
  String _selectedAdhigaramId = 'அனைத்தும்'; // All

  // Firebase instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Like counts cache
  Map<int, int> _likeCounts = {};
  Set<int> _likedKurals = {};

  // Paal definitions with ranges
  final Map<String, Map<String, dynamic>> _paalInfo = {
    'அனைத்தும்': {'name': 'அனைத்தும்', 'range': [1, 1330], 'color': Colors.purple},
    'அறத்துப்பால்': {'name': 'அறத்துப்பால்', 'range': [1, 380], 'color': Colors.green},
    'பொருட்பால்': {'name': 'பொருட்பால்', 'range': [381, 1080], 'color': Colors.blue},
    'காமத்துப்பால்': {'name': 'காமத்துப்பால்', 'range': [1081, 1330], 'color': Colors.red},
  };

  // Commentary authors
  final Map<String, String> _commentaryAuthors = {
    'Vilakam': 'விளக்கம்',
    'Couplet': 'ஆங்கில மொழிபெயர்ப்பு',
    'Kalaingar_Urai': 'கலைஞர் உரை',
    'Parimezhalagar_Urai': 'பரிமேலழகர் உரை',
    'M_Varadharajanar': 'மு. வரதராஜனார் உரை',
    'Solomon_Pappaiya': 'சாலமன் பாப்பையா உரை',
  };

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initializeApp();
    _searchController.addListener(_onSearchChanged);
  }

  Future<void> _initializeApp() async {
    try {
      // Initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      await _loadKurals();
      await _loadLikeCounts();
    } catch (e) {
      setState(() {
        _error = "Failed to initialize app: $e";
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
      _filterKurals();
    });
  }

  Future<void> _loadKurals() async {
    try {
      final String jsonString =
          await rootBundle.loadString("assets/thirukkural.json");
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // Handle the new JSON structure where kurals are indexed by string keys
      final List<dynamic> kuralsList = jsonData.values.toList();
      if (kuralsList.isEmpty) {
        throw Exception("No kurals found in JSON.");
      }

      _kurals = kuralsList.cast<Map<String, dynamic>>();
      _filteredKurals = List.from(_kurals);
      _filterKurals();
    } catch (e) {
      _error = "Failed to load kurals: $e";
    }

    setState(() => _isLoading = false);
  }

  // Load like counts from Firebase
  Future<void> _loadLikeCounts() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('kural_likes').get();
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final kuralId = data['kural_id'] as int;
        final likes = data['likes'] as int;
        _likeCounts[kuralId] = likes;
      }
      setState(() {});
    } catch (e) {
      print("Error loading like counts: $e");
    }
  }

  // Toggle like for a kural
  Future<void> _toggleLike(int kuralId) async {
    try {
      final docRef = _firestore.collection('kural_likes').doc(kuralId.toString());
      
      if (_likedKurals.contains(kuralId)) {
        // Unlike
        _likedKurals.remove(kuralId);
        _likeCounts[kuralId] = (_likeCounts[kuralId] ?? 0) - 1;
        await docRef.update({
          'likes': FieldValue.increment(-1),
        });
      } else {
        // Like
        _likedKurals.add(kuralId);
        _likeCounts[kuralId] = (_likeCounts[kuralId] ?? 0) + 1;
        await docRef.set({
          'kural_id': kuralId,
          'likes': FieldValue.increment(1),
          'last_updated': Timestamp.now(),
        }, SetOptions(merge: true));
      }
      
      setState(() {});
    } catch (e) {
      print("Error toggling like: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('பிழை: $e')),
      );
    }
  }

  void _filterKurals() {
    List<Map<String, dynamic>> filtered = List.from(_kurals);

    // Filter by Paal
    if (_selectedPaal != 'அனைத்தும்') {
      final range = _paalInfo[_selectedPaal]!['range'] as List<int>;
      filtered = filtered.where((kural) {
        final int number = (kural["ID"] as num).toInt();
        return number >= range[0] && number <= range[1];
      }).toList();
    }

    // Filter by Adhigaram
    if (_selectedAdhigaram != 'அனைத்தும்') {
      filtered = filtered.where((kural) {
        final String adhigaram = kural["Adhigaram"] ?? "";
        return adhigaram == _selectedAdhigaram;
      }).toList();
    }

    // Filter by Adhigaram_ID
    if (_selectedAdhigaramId != 'அனைத்தும்') {
      filtered = filtered.where((kural) {
        final int adhigaramId = (kural["Adhigaram_ID"] as num).toInt();
        return adhigaramId.toString() == _selectedAdhigaramId;
      }).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((kural) {
        final query = _searchQuery.toLowerCase();
        
        // Search by number (exact match or contains)
        final numberStr = kural["ID"].toString();
        if (numberStr.contains(query)) return true;
        
        // Search in Tamil text
        final kuralText = (kural["Kural"] ?? "").toString().toLowerCase();
        final meaning = (kural["Vilakam"] ?? "").toString().toLowerCase();
        
        return kuralText.contains(query) || 
               meaning.contains(query);
      }).toList();
    }

    // Sort kurals
    if (_sortBy == 'number') {
      filtered.sort((a, b) => 
          (a["ID"] as num).compareTo(b["ID"] as num));
    } else if (_sortBy == 'random') {
      filtered.shuffle();
    }

    setState(() {
      _filteredKurals = filtered;
    });
  }

  String _getPaalForKural(int number) {
    if (number >= 1 && number <= 380) return 'அறத்துப்பால்';
    if (number >= 381 && number <= 1080) return 'பொருட்பால்';
    if (number >= 1081 && number <= 1330) return 'காமத்துப்பால்';
    return 'அறியாது';
  }

  List<Map<String, dynamic>> _getKuralsForTab(String paal) {
    if (paal == 'அனைத்தும்') return _filteredKurals;
    
    final range = _paalInfo[paal]!['range'] as List<int>;
    return _filteredKurals.where((kural) {
      final int number = (kural["ID"] as num).toInt();
      return number >= range[0] && number <= range[1];
    }).toList();
  }

  // Get unique Adhigaram values from the kurals
  List<String> _getUniqueAdhigarams() {
    final Set<String> adhigarams = {};
    for (var kural in _kurals) {
      final adhigaram = kural["Adhigaram"] as String?;
      if (adhigaram != null && adhigaram.isNotEmpty) {
        adhigarams.add(adhigaram);
      }
    }
    final List<String> sortedList = adhigarams.toList();
    sortedList.sort();
    return ['அனைத்தும்', ...sortedList];
  }

  // Get unique Adhigaram_ID values from the kurals
  List<String> _getUniqueAdhigaramIds() {
    final Set<String> adhigaramIds = {};
    for (var kural in _kurals) {
      final adhigaramId = kural["Adhigaram_ID"].toString();
      if (adhigaramId.isNotEmpty) {
        adhigaramIds.add(adhigaramId);
      }
    }
    final List<String> sortedList = adhigaramIds.toList();
    sortedList.sort((a, b) => int.parse(a).compareTo(int.parse(b)));
    return ['அனைத்தும்', ...sortedList];
  }

  // Share kural content
  void _shareKural(Map<String, dynamic> kural) {
    final kuralText = kural["Kural"].replaceAll("<br />", "\n");
    final meaning = kural["Vilakam"] ?? "";
    final kuralNumber = kural["ID"];
    final paal = _getPaalForKural(kuralNumber);
    
    final shareText = """
திருக்குறள் - $kuralNumber
 $paal

 $kuralText

பொருள்:
 $meaning

#திருக்குறள் #Thirukkural #Tamil
""";
    
    Share.share(shareText, subject: 'திருக்குறள் $kuralNumber');
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('அமைப்புகள்', style: TextStyle(fontSize: 18)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Font Size Slider
                    const Text('எழுத்து அளவு:', style: TextStyle(fontWeight: FontWeight.bold)),
                    Slider(
                      value: _fontSize,
                      min: 14.0,
                      max: 24.0,
                      divisions: 5,
                      label: _fontSize.round().toString(),
                      onChanged: (value) {
                        setDialogState(() {
                          _fontSize = value;
                        });
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Font Family Dropdown
                    const Text('எழுத்துரு:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _fontFamily,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Kavivanar', child: Text('Kavivanar')),
                        DropdownMenuItem(value: 'Lato', child: Text('Lato')),
                        DropdownMenuItem(value: 'Roboto', child: Text('Roboto')),
                      ],
                      onChanged: (value) {
                        setDialogState(() {
                          _fontFamily = value!;
                        });
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Sort Options
                    const Text('வரிசைப்படுத்து:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _sortBy,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'number', child: Text('எண் வரிசை')),
                        DropdownMenuItem(value: 'random', child: Text('குழப்பிய வரிசை')),
                      ],
                      onChanged: (value) {
                        setDialogState(() {
                          _sortBy = value!;
                        });
                        setState(() {
                          _filterKurals();
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Auto Text Size Toggle
                    Row(
                      children: [
                        Checkbox(
                          value: _autoTextSize,
                          onChanged: (value) {
                            setDialogState(() {
                              _autoTextSize = value!;
                            });
                            setState(() {});
                          },
                        ),
                        const Expanded(
                          child: Text('தானியங்கி உரை அளவு', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    
                    // Show Meaning Toggle
                    Row(
                      children: [
                        Checkbox(
                          value: _showMeaning,
                          onChanged: (value) {
                            setDialogState(() {
                              _showMeaning = value!;
                            });
                            setState(() {});
                          },
                        ),
                        const Expanded(
                          child: Text('பொருள் காட்டு', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('சரி'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // New dialog for Adhigaram search
  void _showAdhigaramSearchDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('அதிகாரம் தேடு', style: TextStyle(fontSize: 18)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Adhigaram Dropdown
                    const Text('அதிகாரம்:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedAdhigaram,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: _getUniqueAdhigarams().map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          _selectedAdhigaram = value!;
                        });
                        setState(() {
                          _filterKurals();
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Adhigaram_ID Dropdown
                    const Text('அதிகாரம் ID:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedAdhigaramId,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: _getUniqueAdhigaramIds().map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          _selectedAdhigaramId = value!;
                        });
                        setState(() {
                          _filterKurals();
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Clear Filters Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setDialogState(() {
                            _selectedAdhigaram = 'அனைத்தும்';
                            _selectedAdhigaramId = 'அனைத்தும்';
                          });
                          setState(() {
                            _filterKurals();
                          });
                        },
                        child: const Text('வடிகட்டிகளை அழி'),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('சரி'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showRandomKural() {
    if (_kurals.isNotEmpty) {
      final randomKural = _kurals[DateTime.now().millisecondsSinceEpoch % _kurals.length];
      _showKuralDetail(randomKural);
    }
  }

  void _showAllCommentaries(Map<String, dynamic> kural) {
    final kuralPaal = _getPaalForKural((kural["ID"] as num).toInt());
    final paalColor = _paalInfo[kuralPaal]!['color'] as Color;
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.8,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  paalColor.withOpacity(0.1),
                  Colors.white,
                ],
              ),
            ),
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: paalColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "குறள் ${kural["ID"]} - $kuralPaal",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Kural Text
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: paalColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    kural["Kural"].replaceAll("<br />", "\n"),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: _fontSize + 2, // Always use the custom font size
                      fontFamily: _fontFamily,
                      height: 1.6,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Commentaries
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _commentaryAuthors.entries.map((entry) {
                        final key = entry.key;
                        final authorName = entry.value;
                        final commentary = kural[key] as String?;
                        
                        if (commentary == null || commentary.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: paalColor.withOpacity(0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                authorName,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: paalColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                commentary,
                                textAlign: TextAlign.justify,
                                style: TextStyle(
                                  fontSize: _fontSize - 2, // Always use the custom font size
                                  color: Colors.black87,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                
                // Close button
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.close),
                      label: const Text('மூடு'),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showKuralDetail(Map<String, dynamic> kural) {
    final kuralPaal = _getPaalForKural((kural["ID"] as num).toInt());
    final paalColor = _paalInfo[kuralPaal]!['color'] as Color;
    final kuralId = (kural["ID"] as num).toInt();
    final isLiked = _likedKurals.contains(kuralId);
    final likeCount = _likeCounts[kuralId] ?? 0;
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  paalColor.withOpacity(0.1),
                  Colors.white,
                ],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: paalColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "குறள் ${kural["ID"]} - $kuralPaal",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Kural Text
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: paalColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    kural["Kural"].replaceAll("<br />", "\n"),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: _fontSize + 2, // Always use the custom font size
                      fontFamily: _fontFamily,
                      height: 1.6,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                
                if (_showMeaning && kural["Vilakam"] != null) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'பொருள்:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kural["Vilakam"],
                    textAlign: TextAlign.justify,
                    style: TextStyle(
                      fontSize: _fontSize - 2, // Always use the custom font size
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                ],
                
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.share),
                      label: const Text('பகிர்'),
                      onPressed: () {
                        _shareKural(kural);
                        Navigator.pop(context);
                      },
                    ),
                    TextButton.icon(
                      icon: Icon(isLiked ? Icons.favorite : Icons.favorite_border),
                      label: Text(likeCount.toString()),
                      onPressed: () {
                        _toggleLike(kuralId);
                        Navigator.pop(context);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: isLiked ? Colors.red : null,
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.menu_book),
                      label: const Text('அனைத்து உரைகள்'),
                      onPressed: () {
                        Navigator.pop(context);
                        _showAllCommentaries(kural);
                      },
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.close),
                      label: const Text('மூடு'),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("திருக்குறள்"),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showAdhigaramSearchDialog,
            tooltip: 'அதிகாரம் தேடு',
          ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            onPressed: _showRandomKural,
            tooltip: 'சுருள் குறள்',
          ),
          IconButton(
            icon: const Icon(Icons.menu_book),
            onPressed: () {
              if (_kurals.isNotEmpty) {
                _showAllCommentaries(_kurals[0]); // Show first kural's commentaries as example
              }
            },
            tooltip: 'அனைத்து உரைகள்',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettingsDialog,
            tooltip: 'அமைப்புகள்',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(140),
          child: Column(
            children: [
              // Search Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "எண், குறள் அல்லது பொருள் தேடுக...",
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              
              // Tab Bar
              TabBar(
                controller: _tabController,
                isScrollable: true,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: _paalInfo.entries.map((entry) {
                  final count = _getKuralsForTab(entry.key).length;
                  return Tab(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(entry.value['name']),
                        if (count > 0)
                          Text(
                            '($count)',
                            style: const TextStyle(fontSize: 12),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _error = null;
                          });
                          _initializeApp();
                        },
                        child: const Text('மீண்டும் முயற்சி செய்'),
                      ),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: _paalInfo.keys.map((paal) {
                    final kuralsForTab = _getKuralsForTab(paal);
                    
                    if (kuralsForTab.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isNotEmpty 
                                  ? 'தேடல் முடிவுகள் இல்லை'
                                  : 'இந்தப் பால் தரவு இல்லை',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            if (_searchQuery.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                'வேறு வார்த்தைகளை முயற்சி செய்யுங்கள்',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }
                    
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: kuralsForTab.length,
                      itemBuilder: (context, index) {
                        final kural = kuralsForTab[index];
                        return _buildKuralCard(kural);
                      },
                    );
                  }).toList(),
                ),
    );
  }

  Widget _buildKuralCard(Map<String, dynamic> kural) {
    final kuralNumber = (kural["ID"] as num).toInt();
    final kuralPaal = _getPaalForKural(kuralNumber);
    final paalColor = _paalInfo[kuralPaal]!['color'] as Color;
    final isLiked = _likedKurals.contains(kuralNumber);
    final likeCount = _likeCounts[kuralNumber] ?? 0;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: InkWell(
        onTap: () => _showKuralDetail(kural),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                paalColor.withOpacity(0.05),
                Colors.white,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Header with number and paal
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: paalColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "குறள் $kuralNumber",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: paalColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        kuralPaal,
                        style: TextStyle(
                          fontSize: 12,
                          color: paalColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Kural text
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: paalColor.withOpacity(0.2)),
                  ),
                  child: Text(
                    kural["Kural"].replaceAll("<br />", "\n"),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: _fontSize, // Always use the custom font size
                      fontFamily: _fontFamily,
                      height: 1.6,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                
                // Meaning (if enabled)
                if (_showMeaning && kural["Vilakam"] != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: paalColor.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'பொருள்:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: paalColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          kural["Vilakam"] ?? "",
                          textAlign: TextAlign.justify,
                          style: TextStyle(
                            fontSize: _fontSize - 2, // Always use the custom font size
                            color: Colors.black87,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                // Action buttons
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.share, size: 20),
                      onPressed: () => _shareKural(kural),
                      color: paalColor,
                      tooltip: 'பகிர்',
                    ),
                    Column(
                      children: [
                        IconButton(
                          icon: Icon(
                            isLiked ? Icons.favorite : Icons.favorite_border,
                            size: 20,
                          ),
                          onPressed: () => _toggleLike(kuralNumber),
                          color: isLiked ? Colors.red : paalColor,
                          tooltip: 'விருப்பம்',
                        ),
                        Text(
                          likeCount.toString(),
                          style: TextStyle(
                            fontSize: 12,
                            color: paalColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.menu_book, size: 20),
                      onPressed: () => _showAllCommentaries(kural),
                      color: paalColor,
                      tooltip: 'அனைத்து உரைகள்',
                    ),
                    IconButton(
                      icon: const Icon(Icons.info_outline, size: 20),
                      onPressed: () => _showKuralDetail(kural),
                      color: paalColor,
                      tooltip: 'விவரம்',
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