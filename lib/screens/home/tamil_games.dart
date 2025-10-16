import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:math';

class TamilGamesPage extends StatefulWidget {
  const TamilGamesPage({super.key});

  @override
  State<TamilGamesPage> createState() => _TamilGamesPageState();
}

class _TamilGamesPageState extends State<TamilGamesPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  int _currentGameIndex = 0;
  int _score = 0;
  int _currentLevel = 1;
  bool _isGameActive = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Tamil words database
  final List<TamilWord> _tamilWords = [
    TamilWord(tamil: 'கார்', english: 'Car', emoji: '🚗'),
    TamilWord(tamil: 'ஹெலிகாப்டர்', english: 'Helicopter', emoji: '🚁'),
    TamilWord(tamil: 'மரம்', english: 'Tree', emoji: '🌳'),
    TamilWord(tamil: 'வீடு', english: 'House', emoji: '🏠'),
    TamilWord(tamil: 'புத்தகம்', english: 'Book', emoji: '📚'),
    TamilWord(tamil: 'பள்ளி', english: 'School', emoji: '🏫'),
    TamilWord(tamil: 'மலை', english: 'Mountain', emoji: '⛰️'),
    TamilWord(tamil: 'ஆறு', english: 'River', emoji: '🌊'),
    TamilWord(tamil: 'சூரியன்', english: 'Sun', emoji: '☀️'),
    TamilWord(tamil: 'சந்திரன்', english: 'Moon', emoji: '🌙'),
    TamilWord(tamil: 'பூக்கள்', english: 'Flowers', emoji: '🌸'),
    TamilWord(tamil: 'பறவை', english: 'Bird', emoji: '🦜'),
    TamilWord(tamil: 'நாய்', english: 'Dog', emoji: '🐕'),
    TamilWord(tamil: 'பூனை', english: 'Cat', emoji: '🐈'),
    TamilWord(tamil: 'யானை', english: 'Elephant', emoji: '🐘'),
    TamilWord(tamil: 'சிங்கம்', english: 'Lion', emoji: '🦁'),
    TamilWord(tamil: 'கப்பல்', english: 'Ship', emoji: '🚢'),
    TamilWord(tamil: 'ரயில்', english: 'Train', emoji: '🚂'),
    TamilWord(tamil: 'விமானம்', english: 'Airplane', emoji: '✈️'),
    TamilWord(tamil: 'மிதிவண்டி', english: 'Bicycle', emoji: '🚲'),
  ];

  final List<GameInfo> _games = [
    GameInfo(
      title: 'சொல் பொருத்தும் விளையாட்டு',
      subtitle: 'Word Matching Game',
      icon: Icons.sync_alt,
      color: Colors.blue,
      description: 'தமிழ் மற்றும் ஆங்கில சொற்களை பொருத்தவும்',
    ),
    GameInfo(
      title: 'படம் விடாய் பதில் சொல்',
      subtitle: 'Picture Quiz',
      icon: Icons.image,
      color: Colors.green,
      description: 'படத்தைப் பார்த்து சரியான சொல்லைத் தேர்ந்தெடுக்கவும்',
    ),
    GameInfo(
      title: 'சொல் கலக்கும் விளையாட்டு',
      subtitle: 'Word Scramble',
      icon: Icons.shuffle,
      color: Colors.orange,
      description: 'கலக்கப்பட்ட சொற்களை சரிசெய்யவும்',
    ),
    GameInfo(
      title: 'சொல் அட்டைகள்',
      subtitle: 'Flash Cards',
      icon: Icons.style,
      color: Colors.purple,
      description: 'சொற்களை கற்றுக்கொள்ள அட்டைகளை பயன்படுத்தவும்',
    ),
    GameInfo(
      title: 'எழுத்துக்குறி விளையாட்டு',
      subtitle: 'Spelling Bee',
      icon: Icons.spellcheck,
      color: Colors.red,
      description: 'சரியான எழுத்துக்குறியை எழுதவும்',
    ),
    GameInfo(
      title: 'நினைவக அட்டைகள்',
      subtitle: 'Memory Cards',
      icon: Icons.psychology,
      color: Colors.teal,
      description: 'இணைகளை நினைவில் வைத்து கண்டுபிடிக்கவும்',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFEFF6FF),
              Colors.white,
              Color(0xFFF0F9FF),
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
                        Colors.amber.shade400,
                        Colors.amber.shade600,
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
                                Icons.sports_esports,
                                size: 60,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            FadeInUp(
                              duration: const Duration(milliseconds: 800),
                              child: const Text(
                                'தமிழ் விளையாட்டுகள்',
                                style: TextStyle(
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
                              child: const Text(
                                'Tamil Learning Games',
                                style: TextStyle(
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
                Container(
                  margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.scoreboard, color: Colors.white),
                    onPressed: () => _showScoreDialog(),
                  ),
                ),
              ],
            ),

            // Score and Level Display
            SliverToBoxAdapter(
              child: FadeIn(
                duration: const Duration(milliseconds: 800),
                delay: const Duration(milliseconds: 200),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 30),
                          const SizedBox(height: 5),
                          Text(
                            'மதிப்பெண்',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontFamily: 'HindMadurai',
                            ),
                          ),
                          Text(
                            '$_score',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Icon(Icons.trending_up, color: Colors.green, size: 30),
                          const SizedBox(height: 5),
                          Text(
                            'நிலை',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontFamily: 'HindMadurai',
                            ),
                          ),
                          Text(
                            '$_currentLevel',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Games Grid
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.85,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final game = _games[index];
                    return ZoomIn(
                      delay: Duration(milliseconds: 100 * index),
                      duration: const Duration(milliseconds: 600),
                      child: _buildGameCard(game, index),
                    );
                  },
                  childCount: _games.length,
                ),
              ),
            ),

            // Bottom Space
            const SliverToBoxAdapter(
              child: SizedBox(height: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameCard(GameInfo game, int index) {
    return GestureDetector(
      onTap: () => _startGame(index),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              game.color.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: game.color.withOpacity(0.2),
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
            color: game.color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            splashColor: game.color.withOpacity(0.1),
            highlightColor: game.color.withOpacity(0.05),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          game.color,
                          game.color.withOpacity(0.7),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: game.color.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      game.icon,
                      size: 36,
                      color: Colors.white,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  Text(
                    game.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                      height: 1.3,
                      fontFamily: 'HindMadurai',
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 4),
                  
                  Text(
                    game.subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Container(
                    width: 40,
                    height: 3,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          game.color.withOpacity(0.5),
                          game.color,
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

  void _startGame(int gameIndex) {
    setState(() {
      _currentGameIndex = gameIndex;
      _isGameActive = true;
    });

    switch (gameIndex) {
      case 0:
        _navigateToWordMatchingGame();
        break;
      case 1:
        _navigateToPictureQuizGame();
        break;
      case 2:
        _navigateToWordScrambleGame();
        break;
      case 3:
        _navigateToFlashCardsGame();
        break;
      case 4:
        _navigateToSpellingBeeGame();
        break;
      case 5:
        _navigateToMemoryCardsGame();
        break;
    }
  }

  void _navigateToWordMatchingGame() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WordMatchingGame(
          words: _tamilWords,
          onScoreUpdate: (score) {
            setState(() {
              _score += score;
            });
          },
        ),
      ),
    );
  }

  void _navigateToPictureQuizGame() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PictureQuizGame(
          words: _tamilWords,
          onScoreUpdate: (score) {
            setState(() {
              _score += score;
            });
          },
        ),
      ),
    );
  }

  void _navigateToWordScrambleGame() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WordScrambleGame(
          words: _tamilWords,
          onScoreUpdate: (score) {
            setState(() {
              _score += score;
            });
          },
        ),
      ),
    );
  }

  void _navigateToFlashCardsGame() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FlashCardsGame(
          words: _tamilWords,
          onScoreUpdate: (score) {
            setState(() {
              _score += score;
            });
          },
        ),
      ),
    );
  }

  void _navigateToSpellingBeeGame() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SpellingBeeGame(
          words: _tamilWords,
          onScoreUpdate: (score) {
            setState(() {
              _score += score;
            });
          },
        ),
      ),
    );
  }

  void _navigateToMemoryCardsGame() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MemoryCardsGame(
          words: _tamilWords,
          onScoreUpdate: (score) {
            setState(() {
              _score += score;
            });
          },
        ),
      ),
    );
  }

  void _showScoreDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            const Icon(Icons.emoji_events, color: Colors.amber, size: 30),
            const SizedBox(width: 10),
            Text(
              'உங்கள் மதிப்பெண்கள்',
              style: TextStyle(
                color: Colors.amber.shade700,
                fontWeight: FontWeight.bold,
                fontFamily: 'HindMadurai',
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'மொத்த மதிப்பெண்: $_score',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'தற்போதைய நிலை: $_currentLevel',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: (_score % 100) / 100,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
            ),
            const SizedBox(height: 10),
            Text(
              'அடுத்த நிலைக்கு: ${100 - (_score % 100)} புள்ளிகள்',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontFamily: 'HindMadurai',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('மூடு'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _score = 0;
                _currentLevel = 1;
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.white,
            ),
            child: const Text('மீட்டமை'),
          ),
        ],
      ),
    );
  }
}

// Data Models
class TamilWord {
  final String tamil;
  final String english;
  final String emoji;

  TamilWord({
    required this.tamil,
    required this.english,
    required this.emoji,
  });
}

class GameInfo {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String description;

  GameInfo({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.description,
  });
}

// Game 1: Word Matching Game
class WordMatchingGame extends StatefulWidget {
  final List<TamilWord> words;
  final Function(int) onScoreUpdate;

  const WordMatchingGame({
    super.key,
    required this.words,
    required this.onScoreUpdate,
  });

  @override
  State<WordMatchingGame> createState() => _WordMatchingGameState();
}

class _WordMatchingGameState extends State<WordMatchingGame> {
  late List<TamilWord> _gameWords;
  int _currentWordIndex = 0;
  List<String> _options = [];
  String? _selectedAnswer;
  bool _isAnswered = false;
  int _correctAnswers = 0;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    _gameWords = List.from(widget.words)..shuffle();
    _setupQuestion();
  }

  void _setupQuestion() {
    if (_currentWordIndex < _gameWords.length) {
      final currentWord = _gameWords[_currentWordIndex];
      _options = [currentWord.english];
      
      // Add 3 random wrong answers
      final otherWords = widget.words.where((w) => w != currentWord).toList();
      otherWords.shuffle();
      _options.addAll(otherWords.take(3).map((w) => w.english));
      _options.shuffle();
      
      _selectedAnswer = null;
      _isAnswered = false;
    }
  }

  void _checkAnswer(String answer) {
    setState(() {
      _selectedAnswer = answer;
      _isAnswered = true;
    });

    if (answer == _gameWords[_currentWordIndex].english) {
      _correctAnswers++;
      widget.onScoreUpdate(10);
      
      // Show success animation
      _showSuccessDialog();
    } else {
      _showErrorDialog();
    }

    Future.delayed(const Duration(seconds: 2), () {
      if (_currentWordIndex < _gameWords.length - 1) {
        setState(() {
          _currentWordIndex++;
          _setupQuestion();
        });
      } else {
        _showGameCompleteDialog();
      }
    });
  }

  void _showSuccessDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 10),
            const Text('சரியான பதில்! +10 புள்ளிகள்'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showErrorDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 10),
            Text('தவறான பதில். சரியான பதில்: ${_gameWords[_currentWordIndex].english}'),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showGameCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'விளையாட்டு முடிந்தது!',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 60, color: Colors.amber),
            const SizedBox(height: 10),
            Text(
              'சரியான பதில்கள்: $_correctAnswers/${_gameWords.length}',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'பெற்ற புள்ளிகள்: ${_correctAnswers * 10}',
              style: const TextStyle(fontSize: 16, color: Colors.green),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('மூடு'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('முகப்புக்கு செல்ல'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentWordIndex >= _gameWords.length) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final currentWord = _gameWords[_currentWordIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('சொல் பொருத்தும் விளையாட்டு'),
        backgroundColor: Colors.blue,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFEFF6FF),
              Colors.white,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Progress Bar
              LinearProgressIndicator(
                value: (_currentWordIndex + 1) / _gameWords.length,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
              const SizedBox(height: 10),
              Text(
                '${_currentWordIndex + 1} / ${_gameWords.length}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Question Card
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'இந்த சொல்லுக்கு சரியான ஆங்கில வார்த்தையைத் தேர்ந்தெடுக்கவும்:',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      currentWord.tamil,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                        fontFamily: 'HindMadurai',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      currentWord.emoji,
                      style: const TextStyle(fontSize: 48),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Options
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: _options.length,
                  itemBuilder: (context, index) {
                    final option = _options[index];
                    final isSelected = _selectedAnswer == option;
                    final isCorrect = option == currentWord.english;
                    
                    Color backgroundColor = Colors.white;
                    Color textColor = Colors.blue.shade700;
                    
                    if (_isAnswered && isSelected) {
                      backgroundColor = isCorrect ? Colors.green.shade100 : Colors.red.shade100;
                      textColor = isCorrect ? Colors.green.shade700 : Colors.red.shade700;
                    } else if (_isAnswered && isCorrect) {
                      backgroundColor = Colors.green.shade100;
                      textColor = Colors.green.shade700;
                    }
                    
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      child: ElevatedButton(
                        onPressed: _isAnswered ? null : () => _checkAnswer(option),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: backgroundColor,
                          foregroundColor: textColor,
                          elevation: isSelected ? 8 : 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isSelected ? textColor : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                        ),
                        child: Text(
                          option,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Game 2: Picture Quiz Game
class PictureQuizGame extends StatefulWidget {
  final List<TamilWord> words;
  final Function(int) onScoreUpdate;

  const PictureQuizGame({
    super.key,
    required this.words,
    required this.onScoreUpdate,
  });

  @override
  State<PictureQuizGame> createState() => _PictureQuizGameState();
}

class _PictureQuizGameState extends State<PictureQuizGame> {
  late List<TamilWord> _gameWords;
  int _currentWordIndex = 0;
  List<String> _options = [];
  String? _selectedAnswer;
  bool _isAnswered = false;
  int _correctAnswers = 0;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    _gameWords = List.from(widget.words)..shuffle();
    _setupQuestion();
  }

  void _setupQuestion() {
    if (_currentWordIndex < _gameWords.length) {
      final currentWord = _gameWords[_currentWordIndex];
      _options = [currentWord.tamil];
      
      // Add 3 random wrong answers
      final otherWords = widget.words.where((w) => w != currentWord).toList();
      otherWords.shuffle();
      _options.addAll(otherWords.take(3).map((w) => w.tamil));
      _options.shuffle();
      
      _selectedAnswer = null;
      _isAnswered = false;
    }
  }

  void _checkAnswer(String answer) {
    setState(() {
      _selectedAnswer = answer;
      _isAnswered = true;
    });

    if (answer == _gameWords[_currentWordIndex].tamil) {
      _correctAnswers++;
      widget.onScoreUpdate(10);
      _showSuccessDialog();
    } else {
      _showErrorDialog();
    }

    Future.delayed(const Duration(seconds: 2), () {
      if (_currentWordIndex < _gameWords.length - 1) {
        setState(() {
          _currentWordIndex++;
          _setupQuestion();
        });
      } else {
        _showGameCompleteDialog();
      }
    });
  }

  void _showSuccessDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 10),
            const Text('சரியான பதில்! +10 புள்ளிகள்'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showErrorDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 10),
            Text('தவறான பதில். சரியான பதில்: ${_gameWords[_currentWordIndex].tamil}'),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showGameCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'விளையாட்டு முடிந்தது!',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 60, color: Colors.amber),
            const SizedBox(height: 10),
            Text(
              'சரியான பதில்கள்: $_correctAnswers/${_gameWords.length}',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'பெற்ற புள்ளிகள்: ${_correctAnswers * 10}',
              style: const TextStyle(fontSize: 16, color: Colors.green),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('மூடு'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('முகப்புக்கு செல்ல'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentWordIndex >= _gameWords.length) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final currentWord = _gameWords[_currentWordIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('படம் விடாய் பதில் சொல்'),
        backgroundColor: Colors.green,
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
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Progress Bar
              LinearProgressIndicator(
                value: (_currentWordIndex + 1) / _gameWords.length,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
              ),
              const SizedBox(height: 10),
              Text(
                '${_currentWordIndex + 1} / ${_gameWords.length}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Question Card
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'இந்த படத்திற்கு சரியான தமிழ் சொல்லைத் தேர்ந்தெடுக்கவும்:',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
                    Text(
                      currentWord.emoji,
                      style: const TextStyle(fontSize: 120),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      currentWord.english,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Options
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: _options.length,
                  itemBuilder: (context, index) {
                    final option = _options[index];
                    final isSelected = _selectedAnswer == option;
                    final isCorrect = option == currentWord.tamil;
                    
                    Color backgroundColor = Colors.white;
                    Color textColor = Colors.green.shade700;
                    
                    if (_isAnswered && isSelected) {
                      backgroundColor = isCorrect ? Colors.green.shade100 : Colors.red.shade100;
                      textColor = isCorrect ? Colors.green.shade700 : Colors.red.shade700;
                    } else if (_isAnswered && isCorrect) {
                      backgroundColor = Colors.green.shade100;
                      textColor = Colors.green.shade700;
                    }
                    
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      child: ElevatedButton(
                        onPressed: _isAnswered ? null : () => _checkAnswer(option),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: backgroundColor,
                          foregroundColor: textColor,
                          elevation: isSelected ? 8 : 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isSelected ? textColor : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                        ),
                        child: Text(
                          option,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'HindMadurai',
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Game 3: Word Scramble Game
class WordScrambleGame extends StatefulWidget {
  final List<TamilWord> words;
  final Function(int) onScoreUpdate;

  const WordScrambleGame({
    super.key,
    required this.words,
    required this.onScoreUpdate,
  });

  @override
  State<WordScrambleGame> createState() => _WordScrambleGameState();
}

class _WordScrambleGameState extends State<WordScrambleGame> {
  late List<TamilWord> _gameWords;
  int _currentWordIndex = 0;
  String _scrambledWord = '';
  String _userAnswer = '';
  bool _isAnswered = false;
  int _correctAnswers = 0;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    _gameWords = List.from(widget.words)..shuffle();
    _setupQuestion();
  }

  void _setupQuestion() {
    if (_currentWordIndex < _gameWords.length) {
      final currentWord = _gameWords[_currentWordIndex];
      _scrambledWord = _scrambleWord(currentWord.tamil);
      _userAnswer = '';
      _isAnswered = false;
    }
  }

  String _scrambleWord(String word) {
    final characters = word.split('');
    characters.shuffle();
    return characters.join('');
  }

  void _checkAnswer() {
    if (_userAnswer.isEmpty) return;
    
    setState(() {
      _isAnswered = true;
    });

    if (_userAnswer == _gameWords[_currentWordIndex].tamil) {
      _correctAnswers++;
      widget.onScoreUpdate(15);
      _showSuccessDialog();
    } else {
      _showErrorDialog();
    }

    Future.delayed(const Duration(seconds: 2), () {
      if (_currentWordIndex < _gameWords.length - 1) {
        setState(() {
          _currentWordIndex++;
          _setupQuestion();
        });
      } else {
        _showGameCompleteDialog();
      }
    });
  }

  void _showSuccessDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 10),
            const Text('சரியான பதில்! +15 புள்ளிகள்'),
          ],
        ),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showErrorDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 10),
            Text('தவறான பதில். சரியான பதில்: ${_gameWords[_currentWordIndex].tamil}'),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showGameCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'விளையாட்டு முடிந்தது!',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.orange,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 60, color: Colors.amber),
            const SizedBox(height: 10),
            Text(
              'சரியான பதில்கள்: $_correctAnswers/${_gameWords.length}',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'பெற்ற புள்ளிகள்: ${_correctAnswers * 15}',
              style: const TextStyle(fontSize: 16, color: Colors.orange),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('மூடு'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('முகப்புக்கு செல்ல'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentWordIndex >= _gameWords.length) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final currentWord = _gameWords[_currentWordIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('சொல் கலக்கும் விளையாட்டு'),
        backgroundColor: Colors.orange,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF3E0),
              Colors.white,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Progress Bar
              LinearProgressIndicator(
                value: (_currentWordIndex + 1) / _gameWords.length,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
              ),
              const SizedBox(height: 10),
              Text(
                '${_currentWordIndex + 1} / ${_gameWords.length}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Question Card
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'கலக்கப்பட்ட சொல்லை சரிசெய்து எழுதவும்:',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      currentWord.english,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      currentWord.emoji,
                      style: const TextStyle(fontSize: 48),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Text(
                        _scrambledWord,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                          fontFamily: 'HindMadurai',
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Answer Input
              TextField(
                onChanged: (value) {
                  _userAnswer = value;
                },
                enabled: !_isAnswered,
                decoration: InputDecoration(
                  hintText: 'சரியான சொல்லை இங்கே தட்டச்சு செய்யவும்',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontFamily: 'HindMadurai',
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.orange.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.orange.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.orange, width: 2),
                  ),
                ),
                style: const TextStyle(
                  fontSize: 20,
                  fontFamily: 'HindMadurai',
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 20),
              
              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isAnswered ? null : _checkAnswer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    'சமர்ப்பிக்கவும்',
                    style: TextStyle(
                      fontSize: 18,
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
    );
  }
}

// Game 4: Flash Cards Game
class FlashCardsGame extends StatefulWidget {
  final List<TamilWord> words;
  final Function(int) onScoreUpdate;

  const FlashCardsGame({
    super.key,
    required this.words,
    required this.onScoreUpdate,
  });

  @override
  State<FlashCardsGame> createState() => _FlashCardsGameState();
}

class _FlashCardsGameState extends State<FlashCardsGame> {
  late List<TamilWord> _gameWords;
  int _currentWordIndex = 0;
  bool _showAnswer = false;
  int _learnedWords = 0;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    _gameWords = List.from(widget.words)..shuffle();
  }

  void _nextWord() {
    if (!_showAnswer) {
      setState(() {
        _showAnswer = true;
      });
    } else {
      if (_currentWordIndex < _gameWords.length - 1) {
        setState(() {
          _currentWordIndex++;
          _showAnswer = false;
        });
      } else {
        _showGameCompleteDialog();
      }
    }
  }

  void _markAsLearned() {
    _learnedWords++;
    widget.onScoreUpdate(5);
    _nextWord();
  }

  void _showGameCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'அனைத்து சொற்களையும் கற்றுக்கொண்டீர்கள்!',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.purple,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.school, size: 60, color: Colors.purple),
            const SizedBox(height: 10),
            Text(
              'கற்ற சொற்கள்: $_learnedWords/${_gameWords.length}',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'பெற்ற புள்ளிகள்: ${_learnedWords * 5}',
              style: const TextStyle(fontSize: 16, color: Colors.purple),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('மூடு'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('முகப்புக்கு செல்ல'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentWordIndex >= _gameWords.length) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final currentWord = _gameWords[_currentWordIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('சொல் அட்டைகள்'),
        backgroundColor: Colors.purple,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF3E5F5),
              Colors.white,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Progress Bar
              LinearProgressIndicator(
                value: (_currentWordIndex + 1) / _gameWords.length,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.purple),
              ),
              const SizedBox(height: 10),
              Text(
                '${_currentWordIndex + 1} / ${_gameWords.length}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Flash Card
              GestureDetector(
                onTap: () => setState(() {
                  _showAnswer = !_showAnswer;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.purple.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      if (!_showAnswer) ...[
                        Text(
                          currentWord.emoji,
                          style: const TextStyle(fontSize: 100),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          currentWord.english,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'தட்டவும் பதிலைப் பார்க்க',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                            fontFamily: 'HindMadurai',
                          ),
                        ),
                      ] else ...[
                        Text(
                          currentWord.tamil,
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple,
                            fontFamily: 'HindMadurai',
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          currentWord.english,
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'மீண்டும் தட்டவும் மறைக்க',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                            fontFamily: 'HindMadurai',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _markAsLearned,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'கற்றேன்',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'HindMadurai',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _nextWord,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _showAnswer ? 'அடுத்து' : 'பதிலைப் பார்',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'HindMadurai',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Game 5: Spelling Bee Game
class SpellingBeeGame extends StatefulWidget {
  final List<TamilWord> words;
  final Function(int) onScoreUpdate;

  const SpellingBeeGame({
    super.key,
    required this.words,
    required this.onScoreUpdate,
  });

  @override
  State<SpellingBeeGame> createState() => _SpellingBeeGameState();
}

class _SpellingBeeGameState extends State<SpellingBeeGame> {
  late List<TamilWord> _gameWords;
  int _currentWordIndex = 0;
  String _userAnswer = '';
  bool _isAnswered = false;
  int _correctAnswers = 0;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    _gameWords = List.from(widget.words)..shuffle();
  }

  void _checkAnswer() {
    if (_userAnswer.isEmpty) return;
    
    setState(() {
      _isAnswered = true;
    });

    if (_userAnswer == _gameWords[_currentWordIndex].tamil) {
      _correctAnswers++;
      widget.onScoreUpdate(20);
      _showSuccessDialog();
    } else {
      _showErrorDialog();
    }

    Future.delayed(const Duration(seconds: 2), () {
      if (_currentWordIndex < _gameWords.length - 1) {
        setState(() {
          _currentWordIndex++;
          _userAnswer = '';
          _isAnswered = false;
        });
      } else {
        _showGameCompleteDialog();
      }
    });
  }

  void _showSuccessDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 10),
            const Text('சரியான எழுத்துக்குறி! +20 புள்ளிகள்'),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showErrorDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 10),
            Text('தவறான எழுத்துக்குறி. சரியானது: ${_gameWords[_currentWordIndex].tamil}'),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showGameCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'விளையாட்டு முடிந்தது!',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.spellcheck, size: 60, color: Colors.red),
            const SizedBox(height: 10),
            Text(
              'சரியான எழுத்துக்குறிகள்: $_correctAnswers/${_gameWords.length}',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'பெற்ற புள்ளிகள்: ${_correctAnswers * 20}',
              style: const TextStyle(fontSize: 16, color: Colors.red),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('மூடு'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('முகப்புக்கு செல்ல'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentWordIndex >= _gameWords.length) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final currentWord = _gameWords[_currentWordIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('எழுத்துக்குறி விளையாட்டு'),
        backgroundColor: Colors.red,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFEBEE),
              Colors.white,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Progress Bar
              LinearProgressIndicator(
                value: (_currentWordIndex + 1) / _gameWords.length,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
              ),
              const SizedBox(height: 10),
              Text(
                '${_currentWordIndex + 1} / ${_gameWords.length}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Question Card
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'இந்த ஆங்கில சொல்லுக்கு தமிழ் எழுத்துக்குறியை எழுதவும்:',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                        fontFamily: 'HindMadurai',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      currentWord.english,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      currentWord.emoji,
                      style: const TextStyle(fontSize: 60),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Answer Input
              TextField(
                onChanged: (value) {
                  _userAnswer = value;
                },
                enabled: !_isAnswered,
                decoration: InputDecoration(
                  hintText: 'தமிழ் சொல்லை இங்கே தட்டச்சு செய்யவும்',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontFamily: 'HindMadurai',
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.red.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.red.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                ),
                style: const TextStyle(
                  fontSize: 24,
                  fontFamily: 'HindMadurai',
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 20),
              
              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isAnswered ? null : _checkAnswer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    'சமர்ப்பிக்கவும்',
                    style: TextStyle(
                      fontSize: 18,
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
    );
  }
}

// Game 6: Memory Cards Game
class MemoryCardsGame extends StatefulWidget {
  final List<TamilWord> words;
  final Function(int) onScoreUpdate;

  const MemoryCardsGame({
    super.key,
    required this.words,
    required this.onScoreUpdate,
  });

  @override
  State<MemoryCardsGame> createState() => _MemoryCardsGameState();
}

class _MemoryCardsGameState extends State<MemoryCardsGame> {
  late List<MemoryCard> _cards;
  List<MemoryCard> _flippedCards = [];
  bool _isChecking = false;
  int _matchedPairs = 0;
  int _attempts = 0;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    final selectedWords = widget.words.take(6).toList();
    _cards = [];
    
    for (final word in selectedWords) {
      _cards.add(MemoryCard(word: word, isTamil: true));
      _cards.add(MemoryCard(word: word, isTamil: false));
    }
    
    _cards.shuffle();
  }

  void _flipCard(MemoryCard card) {
    if (_isChecking || card.isFlipped || card.isMatched) return;
    
    setState(() {
      card.isFlipped = true;
      _flippedCards.add(card);
    });
    
    if (_flippedCards.length == 2) {
      _isChecking = true;
      _attempts++;
      
      Future.delayed(const Duration(seconds: 1), () {
        _checkMatch();
      });
    }
  }

  void _checkMatch() {
    final first = _flippedCards[0];
    final second = _flippedCards[1];
    
    if (first.word.tamil == second.word.tamil && first.isTamil != second.isTamil) {
      // Match found
      setState(() {
        first.isMatched = true;
        second.isMatched = true;
        _matchedPairs++;
        _flippedCards.clear();
        _isChecking = false;
      });
      
      widget.onScoreUpdate(25);
      
      if (_matchedPairs == _cards.length ~/ 2) {
        _showGameCompleteDialog();
      }
    } else {
      // No match
      setState(() {
        first.isFlipped = false;
        second.isFlipped = false;
        _flippedCards.clear();
        _isChecking = false;
      });
    }
  }

  void _showGameCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'விளையாட்டு முடிந்தது!',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.teal,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.psychology, size: 60, color: Colors.teal),
            const SizedBox(height: 10),
            Text(
              'முயற்சிகள்: $_attempts',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'பெற்ற புள்ளிகள்: ${_matchedPairs * 25}',
              style: const TextStyle(fontSize: 16, color: Colors.teal),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('மூடு'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('முகப்புக்கு செல்ல'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('நினைவக அட்டைகள்'),
        backgroundColor: Colors.teal,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE0F2F1),
              Colors.white,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Score Display
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.teal.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.green, size: 24),
                        const SizedBox(height: 5),
                        Text(
                          'பொருத்தங்கள்',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            fontFamily: 'HindMadurai',
                          ),
                        ),
                        Text(
                          '$_matchedPairs/${_cards.length ~/ 2}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Icon(Icons.touch_app, color: Colors.teal, size: 24),
                        const SizedBox(height: 5),
                        Text(
                          'முயற்சிகள்',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            fontFamily: 'HindMadurai',
                          ),
                        ),
                        Text(
                          '$_attempts',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Memory Grid
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: _cards.length,
                  itemBuilder: (context, index) {
                    final card = _cards[index];
                    return GestureDetector(
                      onTap: () => _flipCard(card),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        decoration: BoxDecoration(
                          color: card.isFlipped || card.isMatched
                              ? Colors.white
                              : Colors.teal,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.teal.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: Border.all(
                            color: card.isMatched
                                ? Colors.green
                                : Colors.teal.withOpacity(0.5),
                            width: card.isMatched ? 3 : 1,
                          ),
                        ),
                        child: Center(
                          child: card.isFlipped || card.isMatched
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      card.isTamil ? card.word.tamil : card.word.english,
                                      style: TextStyle(
                                        fontSize: card.isTamil ? 18 : 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal,
                                        fontFamily: card.isTamil ? 'HindMadurai' : null,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      card.word.emoji,
                                      style: const TextStyle(fontSize: 24),
                                    ),
                                  ],
                                )
                              : const Icon(
                                  Icons.help_outline,
                                  color: Colors.white,
                                  size: 30,
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MemoryCard {
  final TamilWord word;
  final bool isTamil;
  bool isFlipped = false;
  bool isMatched = false;

  MemoryCard({
    required this.word,
    required this.isTamil,
  });
}