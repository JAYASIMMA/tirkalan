import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'package:flutter/services.dart';

// Blue Theme Colors
class BlueTheme {
  static const Color primaryBlue = Color(0xFF1E3A8A);
  static const Color lightBlue = Color(0xFF3B82F6);
  static const Color accentBlue = Color(0xFF60A5FA);
  static const Color backgroundBlue = Color(0xFFEFF6FF);
  static const Color cardBlue = Color(0xFFDBEAFE);
  static const Color darkBlue = Color(0xFF1E40AF);
}

enum ScanMethod {
  standard,
  devanagari,
  latin,
  combined
}

class OCRScannerPage extends StatefulWidget {
  const OCRScannerPage({super.key});

  @override
  State<OCRScannerPage> createState() => _OCRScannerPageState();
}

class _OCRScannerPageState extends State<OCRScannerPage> with TickerProviderStateMixin {
  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedImage;
  String _extractedText = '';
  bool _isProcessing = false;
  String _processingStatus = '';
  ScanMethod _selectedMethod = ScanMethod.combined;
  
  // Multiple text recognizers
  late TextRecognizer _standardRecognizer;
  late TextRecognizer _devanagariRecognizer;
  late TextRecognizer _latinRecognizer;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initializeTextRecognizers();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  void _initializeTextRecognizers() {
    // Initialize multiple recognizers for different scripts
    _standardRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    _devanagariRecognizer = TextRecognizer(script: TextRecognitionScript.devanagiri);
    _latinRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _standardRecognizer.close();
    _devanagariRecognizer.close();
    _latinRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              BlueTheme.backgroundBlue,
              Colors.white,
              BlueTheme.cardBlue.withOpacity(0.3),
            ],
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
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [BlueTheme.lightBlue, BlueTheme.primaryBlue],
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                ),
                title: const Text(
                  'தமிழ் OCR ஸ்கேனர்',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: true,
              ),
            ),
            
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeaderSection(),
                        const SizedBox(height: 24),
                        _buildScanMethodSelector(),
                        const SizedBox(height: 24),
                        _buildImageSelectionSection(),
                        if (_selectedImage != null) ...[
                          const SizedBox(height: 20),
                          _buildImagePreviewSection(),
                        ],
                        if (_extractedText.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _buildExtractedTextSection(),
                        ],
                        const SizedBox(height: 24),
                        _buildTipsSection(),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            BlueTheme.cardBlue.withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [BlueTheme.lightBlue, BlueTheme.primaryBlue],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: BlueTheme.lightBlue.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(Icons.document_scanner, size: 40, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const Text(
            'தமிழ் உரையை ஸ்கேன் செய்யுங்கள்',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E40AF),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'படங்களிலிருந்து தமிழ் எழுத்துகளை துல்லியமாக பிரித்தெடுக்கவும்',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildScanMethodSelector() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.tune, color: Colors.purple, size: 24),
              ),
              const SizedBox(width: 12),
              const Text(
                'ஸ்கேன் முறை தேர்வு',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E40AF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildMethodOption(
            ScanMethod.combined,
            'ஒருங்கிணைந்த முறை',
            'எல்லா ஸ்கிரிப்டுகளையும் சேர்த்து பயன்படுத்தும் (பரிந்துரைக்கப்படுகிறது)',
            Icons.auto_awesome,
            Colors.green,
          ),
          const SizedBox(height: 12),
          _buildMethodOption(
            ScanMethod.devanagari,
            'தேவநாகரி முறை',
            'தமிழ் மற்றும் இந்திய மொழிகளுக்கு சிறந்தது',
            Icons.language,
            BlueTheme.lightBlue,
          ),
          const SizedBox(height: 12),
          _buildMethodOption(
            ScanMethod.standard,
            'நிலையான முறை',
            'அடிப்படை தமிழ் உரை அடையாளம்',
            Icons.text_fields,
            Colors.orange,
          ),
          const SizedBox(height: 12),
          _buildMethodOption(
            ScanMethod.latin,
            'லத்தீன் முறை',
            'ஆங்கிலம் கலந்த தமிழ் உரைக்கு',
            Icons.abc,
            Colors.purple,
          ),
        ],
      ),
    );
  }

  Widget _buildMethodOption(
    ScanMethod method,
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    final isSelected = _selectedMethod == method;
    return InkWell(
      onTap: () => setState(() => _selectedMethod = method),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.grey.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey.withOpacity(0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? color : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: color, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSelectionSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: BlueTheme.accentBlue.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: BlueTheme.lightBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.camera_alt, color: BlueTheme.primaryBlue, size: 24),
              ),
              const SizedBox(width: 12),
              const Text(
                'படம் தேர்வு செய்யவும்',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E40AF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  onPressed: () => _pickImageWithPermission(ImageSource.camera),
                  icon: Icons.camera_alt,
                  label: 'கேமரா',
                  color: BlueTheme.lightBlue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildActionButton(
                  onPressed: () => _pickImageWithPermission(ImageSource.gallery),
                  icon: Icons.photo_library,
                  label: 'கேலரி',
                  color: BlueTheme.primaryBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreviewSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.preview, color: Colors.green, size: 24),
              ),
              const SizedBox(width: 12),
              const Text(
                'தேர்ந்தெடுக்கப்பட்ட படம்',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E40AF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: BlueTheme.accentBlue.withOpacity(0.3), width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Image.file(_selectedImage!, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 16),
          if (_isProcessing) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: BlueTheme.lightBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: BlueTheme.lightBlue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _processingStatus,
                      style: TextStyle(
                        color: BlueTheme.primaryBlue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            width: double.infinity,
            height: 50,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green, Colors.green.shade700],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: _isProcessing ? null : _extractTamilTextFromImage,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isProcessing)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      else
                        const Icon(Icons.text_fields, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        _isProcessing ? 'செயல்படுத்துகிறது...' : 'தமிழ் உரையை பிரித்தெடு',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExtractedTextSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.text_snippet, color: Colors.orange, size: 24),
              ),
              const SizedBox(width: 12),
              const Text(
                'பிரித்தெடுக்கப்பட்ட தமிழ் உரை',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E40AF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: BlueTheme.backgroundBlue.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: BlueTheme.accentBlue.withOpacity(0.3)),
            ),
            child: SelectableText(
              _extractedText,
              style: const TextStyle(
                fontSize: 16,
                height: 1.6,
                color: Color(0xFF1E40AF),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  onPressed: _copyToClipboard,
                  icon: Icons.copy,
                  label: 'நகலெடு',
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  onPressed: _navigateToDocCreator,
                  icon: Icons.create,
                  label: 'ஆவணம் உருவாக்கு',
                  color: BlueTheme.primaryBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTipsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            BlueTheme.lightBlue.withOpacity(0.1),
            BlueTheme.accentBlue.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BlueTheme.lightBlue.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: BlueTheme.lightBlue, size: 24),
              const SizedBox(width: 12),
              const Text(
                'சிறந்த பலன்களுக்கான குறிப்புகள்',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E40AF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._getTips().map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 4,
                  height: 4,
                  margin: const EdgeInsets.only(top: 8, right: 12),
                  decoration: BoxDecoration(
                    color: BlueTheme.lightBlue,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: Text(
                    tip,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          )).toList(),
        ],
      ),
    );
  }

  List<String> _getTips() {
    return [
      'படம் தெளிவாகவும், நல்ல வெளிச்சத்துடனும் இருக்க வேண்டும்',
      'எழுத்துகள் மங்கலாகவோ அல்லது இருட்டாகவோ இல்லாமல் தெளிவாக இருக்க வேண்டும்',
      'கேமராவை நிலையாக வைத்து படம் எடுக்கவும்',
      'பின்னணி வெள்ளையாக இருந்தால் சிறந்த பலன் கிடைக்கும்',
      'சிறிய எழுத்துகளுக்கு நெருக்கமாக படம் எடுக்கவும்',
      'ஒருங்கிணைந்த முறையை முதலில் முயற்சிக்கவும்',
    ];
  }

  Future<void> _pickImageWithPermission(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        final cameraStatus = await Permission.camera.request();
        if (cameraStatus.isDenied) {
          _showSnackBar('கேமரா அனுமதி தேவை', Colors.red);
          return;
        }
      } else {
        if (Platform.isAndroid) {
          final storageStatus = await Permission.storage.request();
          if (storageStatus.isDenied) {
            final photosStatus = await Permission.photos.request();
            if (photosStatus.isDenied) {
              _showSnackBar('கேலரி அனுமதி தேவை', Colors.red);
              return;
            }
          }
        }
      }

      await _pickImage(source);
    } catch (e) {
      _showSnackBar('அனுமதி பிழை: $e', Colors.red);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2000,
        maxHeight: 2000,
      );
      
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _extractedText = '';
          _processingStatus = '';
        });
      }
    } catch (e) {
      _showSnackBar('படம் தேர்வு செய்வதில் பிழை: $e', Colors.red);
    }
  }

  Future<void> _extractTamilTextFromImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isProcessing = true;
      _processingStatus = 'படத்தை தயார் செய்கிறது...';
    });

    try {
      final inputImage = InputImage.fromFile(_selectedImage!);
      String extractedText = '';

      switch (_selectedMethod) {
        case ScanMethod.standard:
          extractedText = await _extractWithStandardMethod(inputImage);
          break;
        case ScanMethod.devanagari:
          extractedText = await _extractWithDevanagariMethod(inputImage);
          break;
        case ScanMethod.latin:
          extractedText = await _extractWithLatinMethod(inputImage);
          break;
        case ScanMethod.combined:
          extractedText = await _extractWithCombinedMethod(inputImage);
          break;
      }
      
      setState(() {
        _extractedText = extractedText;
        _isProcessing = false;
        _processingStatus = '';
      });

      if (_extractedText.trim().isEmpty) {
        _showSnackBar('படத்தில் தமிழ் உரை கண்டுபிடிக்கப்படவில்லை', Colors.orange);
      } else {
        _showSnackBar('வெற்றி! ${_extractedText.length} எழுத்துகள் பிரித்தெடுக்கப்பட்டன', Colors.green);
      }

    } catch (e) {
      setState(() {
        _isProcessing = false;
        _processingStatus = '';
      });
      _showSnackBar('OCR பிழை: ${e.toString()}', Colors.red);
    }
  }

  Future<String> _extractWithStandardMethod(InputImage inputImage) async {
    setState(() => _processingStatus = 'நிலையான முறையில் ஸ்கேன் செய்கிறது...');
    final result = await _latinRecognizer.processImage(inputImage);
    return _processTamilText(result.text);
  }

  Future<String> _extractWithDevanagariMethod(InputImage inputImage) async {
    setState(() => _processingStatus = 'தேவநாகரி முறையில் ஸ்கேன் செய்கிறது...');
    final result = await _devanagariRecognizer.processImage(inputImage);
    return _processTamilText(result.text);
  }

  Future<String> _extractWithLatinMethod(InputImage inputImage) async {
    setState(() => _processingStatus = 'லத்தீன் முறையில் ஸ்கேன் செய்கிறது...');
    final result = await _latinRecognizer.processImage(inputImage);
    return _processTamilText(result.text);
  }

  Future<String> _extractWithCombinedMethod(InputImage inputImage) async {
    // Combined method: Try multiple recognizers and merge results
    setState(() => _processingStatus = 'பல முறைகளில் ஸ்கேன் செய்கிறது... (1/3)');
    final result1 = await _devanagariRecognizer.processImage(inputImage);
    
    setState(() => _processingStatus = 'பல முறைகளில் ஸ்கேன் செய்கிறது... (2/3)');
    final result2 = await _latinRecognizer.processImage(inputImage);
    
    setState(() => _processingStatus = 'பல முறைகளில் ஸ்கேன் செய்கிறது... (3/3)');
    final result3 = await _standardRecognizer.processImage(inputImage);
    
    setState(() => _processingStatus = 'முடிவுகளை ஒருங்கிணைக்கிறது...');
    
    // Combine and deduplicate results
    Set<String> allText = {};
    allText.add(_processTamilText(result1.text));
    allText.add(_processTamilText(result2.text));
    allText.add(_processTamilText(result3.text));
    
    // Get the longest result (usually most accurate)
    String bestResult = allText.reduce((a, b) => a.length > b.length ? a : b);
    
    return bestResult;
  }

  String _processTamilText(String rawText) {
    if (rawText.isEmpty) return '';
    
    // Tamil Unicode ranges: 0B80-0BFF (Tamil block), 11FC0-11FFF (Tamil Supplement)
    final tamilPattern = RegExp(
      r'[\u0B80-\u0BFF\u11FC0-\u11FFF\s\d\.,;:!?()[\]{}"''\-]+',
      unicode: true,
    );
    
    StringBuffer result = StringBuffer();
    
    // Extract all Tamil text matches
    final matches = tamilPattern.allMatches(rawText);
    for (final match in matches) {
      final matchText = match.group(0);
      if (matchText != null && matchText.trim().isNotEmpty) {
        result.write(matchText);
      }
    }
    
    String finalText = result.toString();
    
    // Clean up the text
    finalText = finalText
        .replaceAll(RegExp(r'\s+'), ' ')  // Multiple spaces to single
        .replaceAll(RegExp(r'\n\s*\n+'), '\n\n')  // Clean line breaks
        .replaceAll(RegExp(r'^\s+|\s+'), '')
        .replaceAll(RegExp(r'\s*([.!?])\s*'), r'$1 ')  // Fix punctuation spacing
        .trim();
    
    return finalText;
  }

  void _copyToClipboard() async {
    if (_extractedText.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: _extractedText));
      _showSnackBar('தமிழ் உரை நகலெடுக்கப்பட்டது!', Colors.green);
    }
  }

  void _navigateToDocCreator() {
    _showSnackBar('ஆவணம் உருவாக்குதல் விரைவில்...', Colors.blue);
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'சரி',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }
}