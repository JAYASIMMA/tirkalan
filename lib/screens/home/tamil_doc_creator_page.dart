// tamil_doc_creator_page.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'dart:io';

// Unified Blue Theme Colors (matching OCR Scanner)
class BlueTheme {
  static const Color primaryBlue = Color(0xFF1E3A8A);
  static const Color lightBlue = Color(0xFF3B82F6);
  static const Color accentBlue = Color(0xFF60A5FA);
  static const Color backgroundBlue = Color(0xFFEFF6FF);
  static const Color cardBlue = Color(0xFFDBEAFE);
  static const Color darkBlue = Color(0xFF1E40AF);
  
  // Additional colors for document creator
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color purpleAccent = Color(0xFF8B5CF6);
}

class TamilDocCreatorPage extends StatefulWidget {
  final String? initialText;
  
  const TamilDocCreatorPage({super.key, this.initialText});

  @override
  State<TamilDocCreatorPage> createState() => _TamilDocCreatorPageState();
}

class _TamilDocCreatorPageState extends State<TamilDocCreatorPage> with SingleTickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _fileNameController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  
  File? _selectedImage;
  String _extractedText = '';
  String _selectedFormat = 'PDF';
  bool _isGenerating = false;
  bool _isProcessingOCR = false;
  bool _showOCRSection = false;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  int _wordCount = 0;
  int _lineCount = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialText != null && widget.initialText!.isNotEmpty) {
      _textController.text = widget.initialText!;
      _updateTextStats();
    }
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  void _updateTextStats() {
    final text = _textController.text.trim();
    setState(() {
      _wordCount = text.isEmpty ? 0 : text.split(RegExp(r'\s+')).length;
      _lineCount = text.isEmpty ? 0 : '\n'.allMatches(text).length + 1;
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _textController.dispose();
    _fileNameController.dispose();
    _titleController.dispose();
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
            _buildSliverAppBar(),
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
                        
                        // Quick Import Button (if no initial text)
                        if (widget.initialText == null || widget.initialText!.isEmpty)
                          _buildQuickImportSection(),
                        
                        const SizedBox(height: 20),
                        _buildDocumentTitleSection(),
                        const SizedBox(height: 20),
                        _buildTextEditorSection(),
                        const SizedBox(height: 20),
                        _buildFileGenerationSection(),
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

  Widget _buildSliverAppBar() {
    return SliverAppBar(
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
        title: const AutoSizeText(
          'தமிழ் ஆவணம் உருவாக்கம்',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          minFontSize: 14,
        ),
        centerTitle: true,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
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
            child: const Icon(Icons.description, size: 40, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const AutoSizeText(
            'தமிழ் ஆவணங்களை உருவாக்குங்கள்',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: BlueTheme.darkBlue,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            minFontSize: 18,
          ),
          const SizedBox(height: 8),
          const AutoSizeText(
            'PDF, Word அல்லது Text வடிவத்தில் தொழில்முறை ஆவணங்களை உருவாக்கவும்',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            minFontSize: 14,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickImportSection() {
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
        border: Border.all(color: BlueTheme.accentBlue.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: BlueTheme.purpleAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.import_export, color: BlueTheme.purpleAccent, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: AutoSizeText(
                  'உரையை இறக்குமதி செய்யுங்கள்',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.darkBlue,
                  ),
                  maxLines: 1,
                  minFontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const AutoSizeText(
            'படத்திலிருந்து உரையை ஸ்கேன் செய்யவும் அல்லது கீழே நேரடியாக தட்டச்சு செய்யவும்',
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
            maxLines: 2,
            minFontSize: 12,
          ),
          const SizedBox(height: 16),
          _buildGradientButton(
            onPressed: () => setState(() => _showOCRSection = !_showOCRSection),
            icon: _showOCRSection ? Icons.expand_less : Icons.document_scanner,
            label: _showOCRSection ? 'ஸ்கேனரை மறை' : 'படம் ஸ்கேன் செய்',
            color: BlueTheme.purpleAccent,
          ),
          if (_showOCRSection) ...[
            const SizedBox(height: 20),
            _buildOCRSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildOCRSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BlueTheme.backgroundBlue.withOpacity(0.5),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: BlueTheme.accentBlue.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: Icons.camera_alt,
                  label: 'கேமரா',
                  color: BlueTheme.lightBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: Icons.photo_library,
                  label: 'கேலரி',
                  color: BlueTheme.primaryBlue,
                ),
              ),
            ],
          ),
          if (_selectedImage != null) ...[
            const SizedBox(height: 16),
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BlueTheme.accentBlue.withOpacity(0.3), width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(_selectedImage!, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 16),
            _buildGradientButton(
              onPressed: _isProcessingOCR ? null : _extractTextFromImage,
              icon: _isProcessingOCR ? null : Icons.text_fields,
              label: _isProcessingOCR ? 'செயல்படுத்துகிறது...' : 'உரையை பிரித்தெடு',
              color: BlueTheme.successGreen,
              isLoading: _isProcessingOCR,
            ),
          ],
          if (_extractedText.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: BlueTheme.successGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BlueTheme.successGreen.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: BlueTheme.successGreen, size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: AutoSizeText(
                          'பிரித்தெடுக்கப்பட்ட உரை:',
                          style: TextStyle(fontWeight: FontWeight.bold, color: BlueTheme.darkBlue),
                          maxLines: 1,
                          minFontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AutoSizeText(
                    _extractedText,
                    style: const TextStyle(fontSize: 14, color: BlueTheme.darkBlue),
                    maxLines: 4,
                    minFontSize: 12,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  _buildGradientButton(
                    onPressed: () {
                      _textController.text += (_textController.text.isEmpty ? '' : '\n\n') + _extractedText;
                      _updateTextStats();
                      setState(() {
                        _showOCRSection = false;
                        _extractedText = '';
                        _selectedImage = null;
                      });
                      _showSnackBar('உரை சேர்க்கப்பட்டது!', BlueTheme.successGreen);
                    },
                    icon: Icons.add,
                    label: 'உரையை சேர்க்கவும்',
                    color: BlueTheme.successGreen,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDocumentTitleSection() {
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
                  color: BlueTheme.lightBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.title, color: BlueTheme.lightBlue, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: AutoSizeText(
                  'ஆவணத்தின் தலைப்பு',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.darkBlue,
                  ),
                  maxLines: 1,
                  minFontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              hintText: 'எ.கா: என் தமிழ் ஆவணம்',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: BlueTheme.lightBlue, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              prefixIcon: Icon(Icons.edit, color: BlueTheme.lightBlue),
              filled: true,
              fillColor: BlueTheme.backgroundBlue.withOpacity(0.3),
            ),
            style: const TextStyle(fontSize: 16, color: BlueTheme.darkBlue),
          ),
        ],
      ),
    );
  }

  Widget _buildTextEditorSection() {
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
        border: Border.all(color: BlueTheme.accentBlue.withOpacity(0.3), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: BlueTheme.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.edit_note, color: BlueTheme.primaryBlue, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: AutoSizeText(
                  'உரை உள்ளீடு',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.darkBlue,
                  ),
                  maxLines: 1,
                  minFontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _textController,
            maxLines: 12,
            decoration: InputDecoration(
              hintText: 'இங்கே உங்கள் தமிழ் உரையை தட்டச்சு செய்யவும்...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: BlueTheme.lightBlue, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              filled: true,
              fillColor: BlueTheme.backgroundBlue.withOpacity(0.3),
              alignLabelWithHint: true,
            ),
            style: const TextStyle(fontSize: 16, height: 1.6, color: BlueTheme.darkBlue),
            onChanged: (value) => _updateTextStats(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.text_fields, size: 16, color: BlueTheme.lightBlue),
              const SizedBox(width: 6),
              Expanded(
                child: AutoSizeText(
                  'எழுத்துகள்: ${_textController.text.length} | வார்த்தைகள்: $_wordCount | வரிகள்: $_lineCount',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  maxLines: 1,
                  minFontSize: 10,
                ),
              ),
              if (_textController.text.isNotEmpty)
                TextButton.icon(
                  onPressed: () {
                    _textController.clear();
                    _updateTextStats();
                  },
                  icon: const Icon(Icons.clear, size: 16),
                  label: const AutoSizeText(
                    'அழி',
                    maxLines: 1,
                    minFontSize: 10,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: BlueTheme.errorRed,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFileGenerationSection() {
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
                  color: BlueTheme.successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.save, color: BlueTheme.successGreen, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: AutoSizeText(
                  'கோப்பு அமைப்புகள்',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.darkBlue,
                  ),
                  maxLines: 1,
                  minFontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // File Name Input
          TextField(
            controller: _fileNameController,
            decoration: InputDecoration(
              labelText: 'கோப்பின் பெயர்',
              labelStyle: TextStyle(color: BlueTheme.darkBlue),
              hintText: 'என் தமிழ் ஆவணம்',
              helperText: 'இடைவெளிகள் தானாக _ ஆக மாற்றப்படும்',
              helperStyle: TextStyle(fontSize: 11, color: Colors.grey[600]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: BlueTheme.lightBlue, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              prefixIcon: Icon(Icons.file_present, color: BlueTheme.lightBlue),
              filled: true,
              fillColor: BlueTheme.backgroundBlue.withOpacity(0.3),
            ),
            style: const TextStyle(fontSize: 16, color: BlueTheme.darkBlue),
          ),
          const SizedBox(height: 20),
          
          // Format Selection
          const AutoSizeText(
            'கோப்பு வகை தேர்வு செய்யவும்:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BlueTheme.darkBlue),
            maxLines: 1,
            minFontSize: 14,
          ),
          const SizedBox(height: 12),
          _buildFormatSelector(),
          const SizedBox(height: 24),
          
          // Generate Button
          _buildGradientButton(
            onPressed: (_textController.text.isEmpty || _isGenerating) ? null : _generateDocument,
            icon: _isGenerating ? null : _getFormatIcon(),
            label: _isGenerating 
                ? 'உருவாக்குகிறது...' 
                : '$_selectedFormat கோப்பு உருவாக்கு',
            color: BlueTheme.primaryBlue,
            isLoading: _isGenerating,
            isLarge: true,
          ),
        ],
      ),
    );
  }

  Widget _buildFormatSelector() {
    return Column(
      children: [
        _buildFormatOption(
          'PDF',
          'உலகளாவிய வடிவம்',
          'அனைத்து சாதனங்களிலும் திறக்கலாம்',
          Icons.picture_as_pdf,
          BlueTheme.errorRed,
        ),
        const SizedBox(height: 12),
        _buildFormatOption(
          'WORD',
          'திருத்தக்கூடிய ஆவணம்',
          'Microsoft Word மற்றும் LibreOffice (RTF)',
          Icons.description,
          BlueTheme.lightBlue,
        ),
        const SizedBox(height: 12),
        _buildFormatOption(
          'TEXT',
          'எளிய உரை',
          'எந்த எடிட்டரிலும் திறக்கலாம்',
          Icons.text_snippet,
          BlueTheme.successGreen,
        ),
      ],
    );
  }

  Widget _buildFormatOption(
    String format,
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    final isSelected = _selectedFormat == format;
    return InkWell(
      onTap: () => setState(() => _selectedFormat = format),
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
                  AutoSizeText(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? color : Colors.black87,
                    ),
                    maxLines: 1,
                    minFontSize: 13,
                  ),
                  const SizedBox(height: 4),
                  AutoSizeText(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    maxLines: 2,
                    minFontSize: 10,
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
              const Expanded(
                child: AutoSizeText(
                  'சிறந்த பலன்களுக்கான குறிப்புகள்',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: BlueTheme.darkBlue,
                  ),
                  maxLines: 1,
                  minFontSize: 14,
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
                  child: AutoSizeText(
                    tip,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      height: 1.4,
                    ),
                    minFontSize: 12,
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
      'தலைப்பு மற்றும் கோப்பு பெயரை தெளிவாக கொடுங்கள்',
      'PDF ஆவணங்கள் அனைத்து சாதனங்களிலும் ஒரே மாதிரி காண்பிக்கும்',
      'WORD (RTF) வடிவம் எந்த வேர்ட் எடிட்டரிலும் திருத்தலாம்',
      'நீண்ட ஆவணங்களுக்கு PDF பரிந்துரைக்கப்படுகிறது',
      'ஆவணத்தை உருவாக்கிய பின் பகிர்வு விருப்பம் கிடைக்கும்',
    ];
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
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              AutoSizeText(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 1,
                minFontSize: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGradientButton({
    required VoidCallback? onPressed,
    IconData? icon,
    required String label,
    required Color color,
    bool isLoading = false,
    bool isLarge = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: isLarge ? 56 : 50,
      child: Container(
        decoration: BoxDecoration(
          gradient: onPressed == null
              ? LinearGradient(colors: [Colors.grey, Colors.grey.shade600])
              : LinearGradient(colors: [color, color.withOpacity(0.8)]),
          borderRadius: BorderRadius.circular(15),
          boxShadow: onPressed == null
              ? []
              : [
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
                if (isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                else if (icon != null)
                  Icon(icon, color: Colors.white, size: isLarge ? 24 : 20),
                if (icon != null || isLoading) const SizedBox(width: 8),
                AutoSizeText(
                  label,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: isLarge ? 16 : 14,
                  ),
                  maxLines: 1,
                  minFontSize: isLarge ? 14 : 12,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getFormatIcon() {
    switch (_selectedFormat) {
      case 'PDF':
        return Icons.picture_as_pdf;
      case 'TEXT':
        return Icons.text_snippet;
      case 'WORD':
        return Icons.description;
      default:
        return Icons.create;
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        final cameraStatus = await Permission.camera.request();
        if (cameraStatus.isDenied) {
          _showSnackBar('கேமரா அனுமதி தேவை', BlueTheme.errorRed);
          return;
        }
      } else {
        if (Platform.isAndroid) {
          final storageStatus = await Permission.storage.request();
          if (storageStatus.isDenied) {
            final photosStatus = await Permission.photos.request();
            if (photosStatus.isDenied) {
              _showSnackBar('கேலரி அனுமதி தேவை', BlueTheme.errorRed);
              return;
            }
          }
        }
      }

      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 2000,
        maxHeight: 2000,
      );
      
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _extractedText = '';
        });
      }
    } catch (e) {
      _showSnackBar('படம் தேர்வு செய்வதில் பிழை: $e', BlueTheme.errorRed);
    }
  }

  Future<void> _extractTextFromImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isProcessingOCR = true;
    });

    try {
      final inputImage = InputImage.fromFile(_selectedImage!);
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.devanagiri);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);

      setState(() {
        _extractedText = _processTamilText(recognizedText.text);
        _isProcessingOCR = false;
      });

      await textRecognizer.close();

      if (_extractedText.isEmpty) {
        _showSnackBar('படத்தில் உரை கண்டுபிடிக்கப்படவில்லை', BlueTheme.warningOrange);
      } else {
        _showSnackBar('உரை வெற்றிகரமாக பிரித்தெடுக்கப்பட்டது!', BlueTheme.successGreen);
      }
    } catch (e) {
      setState(() {
        _isProcessingOCR = false;
      });
      _showSnackBar('உரை பிரித்தெடுப்பதில் பிழை: $e', BlueTheme.errorRed);
    }
  }

  String _processTamilText(String rawText) {
    if (rawText.isEmpty) return '';
    
    // Tamil Unicode ranges
    final tamilPattern = RegExp(
      r'[\u0B80-\u0BFF\u11FC0-\u11FFF\s\d\.,;:!?()[\]{}"''\-]+',
      unicode: true,
    );
    
    StringBuffer result = StringBuffer();
    final matches = tamilPattern.allMatches(rawText);
    
    for (final match in matches) {
      final matchText = match.group(0);
      if (matchText != null && matchText.trim().isNotEmpty) {
        result.write(matchText);
      }
    }
    
    String finalText = result.toString();
    finalText = finalText
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'\n\s*\n+'), '\n\n')
        .replaceAll(RegExp(r'^\s+|\s+'), ' ')
        .trim();
    
    return finalText;
  }

  Future<void> _generateDocument() async {
    if (_textController.text.isEmpty) {
      _showSnackBar('உரையை உள்ளிடவும்', BlueTheme.warningOrange);
      return;
    }

    String fileName = _fileNameController.text.trim();
    if (fileName.isEmpty) {
      fileName = _titleController.text.trim().isEmpty
          ? 'Tamil_Document_${DateTime.now().millisecondsSinceEpoch}'
          : _titleController.text.trim();
    }
    
    // Sanitize filename
    fileName = fileName.replaceAll(RegExp(r'[/\\:*?"<>|]'), '_')
                       .replaceAll(RegExp(r'\s+'), '_');

    setState(() {
      _isGenerating = true;
    });

    try {
      final permissionStatus = await Permission.storage.request();
      if (permissionStatus.isGranted || permissionStatus.isLimited) {
        final directory = await getApplicationDocumentsDirectory();
        
        String filePath;
        if (_selectedFormat == 'PDF') {
          filePath = await _generatePDF(fileName, directory.path);
        } else if (_selectedFormat == 'TEXT') {
          filePath = await _generateTextFile(fileName, directory.path);
        } else if (_selectedFormat == 'WORD') {
          filePath = await _generateWordFile(fileName, directory.path);
        } else {
          throw Exception('Invalid format selected');
        }

        _showSuccessDialog(filePath, fileName);
      } else {
        _showSnackBar('கோப்பு சேமிப்பதற்கு அனுமதி தேவை', BlueTheme.errorRed);
      }
    } catch (e) {
      _showSnackBar('கோப்பு உருவாக்குவதில் பிழை: $e', BlueTheme.errorRed);
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  Future<String> _generatePDF(String fileName, String directoryPath) async {
    final pdf = pw.Document();
    final title = _titleController.text.trim().isEmpty 
        ? 'தமிழ் ஆவணம்' 
        : _titleController.text.trim();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            // Title
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: PdfColors.blue50,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue900,
                ),
                textAlign: pw.TextAlign.center,
              ),
            ),
            pw.SizedBox(height: 24),
            
            // Content
            pw.Text(
              _textController.text,
              style: const pw.TextStyle(
                fontSize: 14,
                lineSpacing: 1.8,
              ),
              textAlign: pw.TextAlign.justify,
            ),
            
            pw.SizedBox(height: 20),
            
            // Footer
            pw.Divider(color: PdfColors.blue200),
            pw.SizedBox(height: 8),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'உருவாக்கப்பட்ட தேதி: ${_formatDate(DateTime.now())}',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontStyle: pw.FontStyle.italic,
                    color: PdfColors.grey700,
                  ),
                ),
                pw.Text(
                  'தமிழ் ஆவண உருவாக்கி',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontStyle: pw.FontStyle.italic,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
          ];
        },
      ),
    );

    final file = File('$directoryPath/$fileName.pdf');
    await file.writeAsBytes(await pdf.save());
    return file.path;
  }

  Future<String> _generateTextFile(String fileName, String directoryPath) async {
    final title = _titleController.text.trim().isEmpty 
        ? 'தமிழ் ஆவணம்' 
        : _titleController.text.trim();

    final content = '''$title
${'=' * title.length}

${_textController.text}

---
உருவாக்கப்பட்ட தேதி: ${_formatDate(DateTime.now())}
தமிழ் ஆவண உருவாக்கி மூலம் உருவாக்கப்பட்டது
''';

    final file = File('$directoryPath/$fileName.txt');
    await file.writeAsString(content, encoding: utf8);
    return file.path;
  }

  Future<String> _generateWordFile(String fileName, String directoryPath) async {
    final title = _titleController.text.trim().isEmpty 
        ? 'தமிழ் ஆவணம்' 
        : _titleController.text.trim();

    // RTF with Unicode support
    final content = '''{\\rtf1\\ansi\\ansicpg1252\\deff0\\nouicompat{\\fonttbl{\\f0\\fnil\\fcharset0 Arial;}}
{\\colortbl ;\\red0\\green0\\blue0;\\red30\\green58\\blue138;}
\\viewkind4\\uc1
\\pard\\sa200\\sl276\\slmult1\\cf2\\b\\fs32 $title\\par
\\cf1\\b0\\fs24\\par
${_textController.text.replaceAll('\n', '\\par\n')}\\par
\\par
\\fs20\\i ---\\par
உருவாக்கப்பட்ட தேதி: ${_formatDate(DateTime.now())}\\par
தமிழ் ஆவண உருவாக்கி மூலம் உருவாக்கப்பட்டது\\i0\\par
}''';

    final file = File('$directoryPath/$fileName.rtf');
    await file.writeAsString(content, encoding: utf8);
    return file.path;
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              backgroundColor == BlueTheme.successGreen ? Icons.check_circle :
              backgroundColor == BlueTheme.errorRed ? Icons.error :
              Icons.info,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AutoSizeText(
                message,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: Colors.white,
                ),
                maxLines: 2,
                minFontSize: 12,
              ),
            ),
          ],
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

  void _showSuccessDialog(String filePath, String fileName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [BlueTheme.successGreen, BlueTheme.successGreen.withOpacity(0.7)],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: Colors.white, size: 40),
            ),
            const SizedBox(height: 16),
            const AutoSizeText(
              'வெற்றி!',
              style: TextStyle(
                color: BlueTheme.successGreen,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
              maxLines: 1,
              minFontSize: 20,
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AutoSizeText(
              'உங்கள் $_selectedFormat ஆவணம் வெற்றிகரமாக உருவாக்கப்பட்டது',
              style: const TextStyle(fontSize: 16, color: BlueTheme.darkBlue),
              textAlign: TextAlign.center,
              maxLines: 2,
              minFontSize: 14,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: BlueTheme.backgroundBlue,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BlueTheme.accentBlue.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.file_present, color: BlueTheme.lightBlue, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AutoSizeText(
                      '$fileName.${_selectedFormat.toLowerCase()}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: BlueTheme.darkBlue,
                      ),
                      maxLines: 2,
                      minFontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            
            // Action Buttons
            _buildDialogButton(
              label: 'பகிர்',
              icon: Icons.share,
              color: BlueTheme.lightBlue,
              onPressed: () {
                Navigator.pop(context);
                Share.shareXFiles([XFile(filePath)], text: 'என் தமிழ் ஆவணம்');
              },
            ),
            const SizedBox(height: 10),
            _buildDialogButton(
              label: 'மற்றொன்று உருவாக்கு',
              icon: Icons.add_circle,
              color: BlueTheme.primaryBlue,
              onPressed: () {
                Navigator.pop(context);
                _textController.clear();
                _titleController.clear();
                _fileNameController.clear();
                _updateTextStats();
                setState(() {});
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const AutoSizeText(
              'மூடு',
              style: TextStyle(color: Colors.grey),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: AutoSizeText(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          maxLines: 1,
          minFontSize: 13,
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      ),
    );
  }
}