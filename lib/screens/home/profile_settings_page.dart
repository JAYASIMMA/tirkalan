import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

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

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();

  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  String _selectedLanguage = 'தமிழ்';
  String _profileImageUrl = ''; // Stored as an empty string, never null
  bool _isLoading = true;
  bool _isUploadingImage = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  // Using the default Realtime Database instance for simplicity, as per project facts.
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  User? _currentUser; // User can be null if not logged in
  DatabaseReference? _userProfileRef; // Database reference can be null if no user
  DatabaseReference? _userSettingsRef; // Database reference can be null if no user

  @override
  void initState() {
    super.initState();
    _currentUser = _auth.currentUser; // Get the current user

    if (_currentUser != null) {
      // Initialize database references only if a user is logged in
      _userProfileRef = _database.child('users').child(_currentUser!.uid).child('profile');
      _userSettingsRef = _database.child('users').child(_currentUser!.uid).child('settings');
      _loadUserProfile();
    } else {
      // Handle the case where no user is logged in
      _nameController.text = 'Guest User';
      _emailController.text = 'guest@example.com';
      _phoneController.text = '';
      _bioController.text = 'Please log in to manage your profile.';
      setState(() {
        _isLoading = false;
      });
      // Show a message to the user after the build cycle completes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('நீங்கள் உள்நுழைந்திருக்க வேண்டும்!')),
        );
      });
    }
  }

  void _loadUserProfile() async {
    // Ensure references are not null before proceeding
    if (_userProfileRef == null || _userSettingsRef == null) {
      setState(() { _isLoading = false; }); // Stop loading if no user/refs
      return;
    }

    try {
      DataSnapshot profileSnapshot = await _userProfileRef!.get();
      if (profileSnapshot.exists && profileSnapshot.value != null) {
        final data = Map<String, dynamic>.from(profileSnapshot.value as Map);
        setState(() {
          _nameController.text = data['displayName'] ?? '';
          _emailController.text = data['email'] ?? _currentUser?.email ?? '';
          _phoneController.text = data['phoneNumber'] ?? '';
          _bioController.text = data['bio'] ?? '';
          _profileImageUrl = data['profileImageUrl'] ?? ''; // Safely get URL, default to empty string
        });
      } else {
        // If profile data doesn't exist, set initial values and save them
        setState(() {
          _nameController.text = _currentUser?.displayName ?? 'பயனர் பெயர்';
          _emailController.text = _currentUser?.email ?? 'user@example.com';
          _phoneController.text = '';
          _bioController.text = 'தமிழ் மொழி மற்றும் இலக்கியத்தில் ஆர்வமுள்ளவர்';
          _profileImageUrl = _currentUser?.photoURL ?? ''; // Use Firebase Auth photoURL as default, or empty string
        });
        await _userProfileRef!.set({ // Use set to create the node if it doesn't exist
          'displayName': _nameController.text,
          'email': _emailController.text,
          'phoneNumber': _phoneController.text,
          'bio': _bioController.text,
          'profileImageUrl': _profileImageUrl,
        });
      }

      DataSnapshot settingsSnapshot = await _userSettingsRef!.get();
      if (settingsSnapshot.exists && settingsSnapshot.value != null) {
        final data = Map<String, dynamic>.from(settingsSnapshot.value as Map);
        setState(() {
          _notificationsEnabled = data['notificationsEnabled'] ?? true;
          _darkModeEnabled = data['darkModeEnabled'] ?? false;
          _selectedLanguage = data['selectedLanguage'] ?? 'தமிழ்';
        });
      } else {
        // If settings data doesn't exist, set initial values and save them
        setState(() {
          _notificationsEnabled = true;
          _darkModeEnabled = false;
          _selectedLanguage = 'தமிழ்';
        });
        await _userSettingsRef!.set({ // Use set to create the node if it doesn't exist
          'notificationsEnabled': _notificationsEnabled,
          'darkModeEnabled': _darkModeEnabled,
          'selectedLanguage': _selectedLanguage,
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('சுயவிவரம் ஏற்றும் பிழை: $e')),
      );
      print("Error loading user profile: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              BlueTheme.backgroundBlue,
              Colors.white,
              BlueTheme.cardBlue,
            ],
            stops: const [0.0, 0.5, 1.0],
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
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        BlueTheme.gradientStart,
                        BlueTheme.gradientEnd,
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                ),
                title: FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: const Text(
                    "சுயவிவர அமைப்புகள்",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                centerTitle: true,
              ),
            ),
            if (_isLoading)
              SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(BlueTheme.lightBlue),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    FadeInUp(
                      duration: const Duration(milliseconds: 600),
                      child: _buildProfilePictureSection(),
                    ),
                    const SizedBox(height: 24),
                    FadeInUp(
                      delay: const Duration(milliseconds: 200),
                      duration: const Duration(milliseconds: 600),
                      child: _buildPersonalInfoSection(),
                    ),
                    const SizedBox(height: 24),
                    FadeInUp(
                      delay: const Duration(milliseconds: 400),
                      duration: const Duration(milliseconds: 600),
                      child: _buildAppSettingsSection(),
                    ),
                    const SizedBox(height: 24),
                    FadeInUp(
                      delay: const Duration(milliseconds: 600),
                      duration: const Duration(milliseconds: 600),
                      child: _buildAccountActionsSection(),
                    ),
                    const SizedBox(height: 24),
                    FadeInUp(
                      delay: const Duration(milliseconds: 800),
                      duration: const Duration(milliseconds: 600),
                      child: _buildSaveButton(),
                    ),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilePictureSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, BlueTheme.cardBlue.withOpacity(0.3)],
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
        children: [
          Stack(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [BlueTheme.lightBlue, BlueTheme.primaryBlue],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: BlueTheme.lightBlue.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: _isUploadingImage
                    ? Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : _profileImageUrl.isEmpty // Check if the URL is empty
                        ? const Icon(Icons.person, size: 50, color: Colors.white)
                        : ClipOval(
                            child: Image.network(
                              _profileImageUrl, // Use the stored profile image URL
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.person, size: 50, color: Colors.white),
                            ),
                          ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: BlueTheme.accentBlue,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                    onPressed: _isUploadingImage ? null : _changeProfilePicture, // Disable button during upload
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'சுயவிவர படம் மாற்றவும்',
            style: TextStyle(
              color: BlueTheme.darkBlue,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, BlueTheme.cardBlue.withOpacity(0.3)],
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
          Text(
            'தனிப்பட்ட தகவல்கள்',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: BlueTheme.darkBlue,
            ),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _nameController,
            label: 'பெயர்',
            icon: Icons.person,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _emailController,
            label: 'மின்னஞ்சல்',
            icon: Icons.email,
            readOnly: true, // Email usually cannot be changed directly from here
            hintText: 'மின்னஞ்சல் மாற்ற அமைப்புகளுக்கு செல்க',
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _phoneController,
            label: 'தொலைபேசி எண்',
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _bioController,
            label: 'சுயவிவரம்',
            icon: Icons.info,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
    String? hintText,
  }) {
    return Container(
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
        controller: controller,
        maxLines: maxLines,
        readOnly: readOnly,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: BlueTheme.darkBlue),
          prefixIcon: Icon(icon, color: BlueTheme.lightBlue),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          hintText: hintText,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildAppSettingsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, BlueTheme.cardBlue.withOpacity(0.3)],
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
          Text(
            'பயன்பாட்டு அமைப்புகள்',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: BlueTheme.darkBlue,
            ),
          ),
          const SizedBox(height: 16),
          _buildSwitchTile(
            title: 'அறிவிப்புகள்',
            subtitle: 'புஷ் அறிவிப்புகளை இயக்கவும்',
            icon: Icons.notifications,
            value: _notificationsEnabled,
            onChanged: (value) => setState(() => _notificationsEnabled = value),
          ),
          const SizedBox(height: 12),
          _buildSwitchTile(
            title: 'இருண்ட பயன்முறை',
            subtitle: 'இருண்ட தீம் பயன்படுத்தவும்',
            icon: Icons.dark_mode,
            value: _darkModeEnabled,
            onChanged: (value) => setState(() => _darkModeEnabled = value),
          ),
          const SizedBox(height: 12),
          _buildLanguageSelector(),
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: BlueTheme.lightBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: BlueTheme.lightBlue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: BlueTheme.darkBlue,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: BlueTheme.darkBlue.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: BlueTheme.lightBlue,
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return Container(
      padding: const EdgeInsets.all(12),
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: BlueTheme.lightBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.language, color: BlueTheme.lightBlue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'மொழி',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: BlueTheme.darkBlue,
                  ),
                ),
                Text(
                  'பயன்பாட்டு மொழியை தேர்ந்தெடுக்கவும்',
                  style: TextStyle(
                    fontSize: 12,
                    color: BlueTheme.darkBlue.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          DropdownButton<String>(
            value: _selectedLanguage,
            underline: const SizedBox(),
            items: ['தமிழ்', 'English', 'हिन्दी'].map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() => _selectedLanguage = newValue);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAccountActionsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, BlueTheme.cardBlue.withOpacity(0.3)],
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
          Text(
            'கணக்கு செயல்கள்',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: BlueTheme.darkBlue,
            ),
          ),
          const SizedBox(height: 16),
          _buildActionTile(
            title: 'கடவுச்சொல் மாற்றவும்',
            icon: Icons.lock_reset,
            onTap: _changePassword,
          ),
          const SizedBox(height: 12),
          _buildActionTile(
            title: 'தரவு ஏற்றுமதி',
            icon: Icons.download,
            onTap: _exportData,
          ),
          const SizedBox(height: 12),
          _buildActionTile(
            title: 'கணக்கை நீக்கவும்',
            icon: Icons.delete_forever,
            onTap: _deleteAccount,
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Container(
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
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDestructive
                ? Colors.red.withOpacity(0.1)
                : BlueTheme.lightBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: isDestructive ? Colors.red : BlueTheme.lightBlue,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isDestructive ? Colors.red : BlueTheme.darkBlue,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: BlueTheme.darkBlue.withOpacity(0.5),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [BlueTheme.gradientStart, BlueTheme.gradientEnd],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: BlueTheme.lightBlue.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: (_isLoading || _isUploadingImage) ? null : _saveSettings, // Disable if loading or uploading
          child: Center(
            child: (_isLoading || _isUploadingImage)
                ? CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  )
                : const Text(
                    'அமைப்புகளை சேமிக்கவும்',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  void _changeProfilePicture() async {
    // Ensure a user is logged in before allowing image upload
    if (_currentUser == null || _userProfileRef == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('சுயவிவரப் படத்தைப் பதிவேற்ற உள்நுழையவும்.')),
      );
      return;
    }

    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image == null) {
      return; // User cancelled image selection
    }

    setState(() {
      _isUploadingImage = true; // Set loading state for image upload
    });

    try {
      File file = File(image.path);
      // Use the currentUser's UID as part of the file name to ensure uniqueness and match storage rules
      String fileName = 'profile_image_${_currentUser!.uid}.jpg';
      Reference storageRef = _storage.ref().child('users/${_currentUser!.uid}/$fileName');

      // !!! IMPORTANT DEBUGGING STEP !!!
      // Print the full path that your app is trying to upload to.
      // Compare this EXACT path to your Firebase Storage Security Rules.
      print('Attempting to upload profile picture to: ${storageRef.fullPath}');

      UploadTask uploadTask = storageRef.putFile(file);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      setState(() {
        _profileImageUrl = downloadUrl; // Update local state with the new URL
      });
      // Update the Realtime Database with the new profile image URL
      await _userProfileRef!.update({'profileImageUrl': downloadUrl});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('சுயவிவரப் படம் வெற்றிகரமாகப் பதிவேற்றப்பட்டது!'), backgroundColor: Colors.green),
      );
    } on FirebaseException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('படத்தைப் பதிவேற்றுவதில் பிழை ஏற்பட்டது: ${e.message}')),
      );
      print("Error uploading profile picture: $e");
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('படத்தைப் பதிவேற்றுவதில் ஒரு எதிர்பாராத பிழை ஏற்பட்டது: $e')),
      );
      print("Unexpected error uploading profile picture: $e");
    } finally {
      setState(() {
        _isUploadingImage = false; // Reset loading state
      });
    }
  }

  void _changePassword() async {
    if (_currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('நீங்கள் உள்நுழைந்திருக்க வேண்டும்!')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('கடவுச்சொல் மாற்றும் அம்சம் விரைவில்...')),
    );
  }

  void _exportData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('தரவு ஏற்றுமதி அம்சம் விரைவில்...')),
    );
  }

  void _deleteAccount() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('கணக்கை நீக்கவும்'),
        content: const Text('நீங்கள் உறுதியாக உங்கள் கணக்கை நீக்க விரும்புகிறீர்களா? இந்த செயல்பாடு மாற்றியமைக்க முடியாது.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ரத்து'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              if (_currentUser == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('நீங்கள் உள்நுழைந்திருக்க வேண்டும்!')),
                );
                return;
              }
              setState(() { _isLoading = true; });

              try {
                // Remove user data from Realtime Database
                await _database.child('users').child(_currentUser!.uid).remove();

                // Attempt to delete profile image from Storage
                final String imageFileName = 'profile_image_${_currentUser!.uid}.jpg';
                final Reference imageRef = _storage.ref().child('users/${_currentUser!.uid}/$imageFileName');
                try {
                  await imageRef.delete();
                  print('Profile image deleted from Storage.');
                } catch (e) {
                  // Handle cases where image might not exist (e.g., user never uploaded one)
                  print('No profile image found or error deleting from Storage: $e');
                }

                // Delete the Firebase Authentication user
                await _currentUser!.delete();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('கணக்கு வெற்றிகரமாக நீக்கப்பட்டது.'),
                    backgroundColor: Colors.green,
                  ),
                );
                // Optionally, navigate to a login or welcome screen after account deletion
                // Navigator.of(context).pushAndRemoveUntil(
                //   MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                //   (Route<dynamic> route) => false,
                // );
              } on FirebaseAuthException catch (e) {
                String message = 'கணக்கு நீக்கும் பிழை: ${e.message}';
                if (e.code == 'requires-recent-login') {
                  message = 'இந்த செயலைச் செய்ய, சமீபத்தில் உள்நுழையவும்.';
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(message), backgroundColor: Colors.red),
                );
                print("Error deleting account: $e");
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('கணக்கை நீக்குவதில் ஒரு பிழை ஏற்பட்டது: $e'), backgroundColor: Colors.red),
                );
                print("General error deleting account: $e");
              } finally {
                setState(() { _isLoading = false; });
              }
            },
            child: const Text('நீக்கவும்', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _saveSettings() async {
    // Ensure user and database references are available
    if (_currentUser == null || _userProfileRef == null || _userSettingsRef == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('நீங்கள் உள்நுழைந்திருக்க வேண்டும் அல்லது பிழை ஏற்பட்டது!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() { _isLoading = true; }); // Start loading indicator

    try {
      // Update user profile data in Realtime Database
      await _userProfileRef!.update({
        'displayName': _nameController.text,
        'phoneNumber': _phoneController.text,
        'bio': _bioController.text,
        'profileImageUrl': _profileImageUrl, // Save the current profile image URL
      });

      // Update user application settings in Realtime Database
      await _userSettingsRef!.update({
        'notificationsEnabled': _notificationsEnabled,
        'darkModeEnabled': _darkModeEnabled,
        'selectedLanguage': _selectedLanguage,
      });

      // Update Firebase Authentication user's display name if it has changed
      if (_currentUser!.displayName != _nameController.text) {
        await _currentUser!.updateDisplayName(_nameController.text);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('அமைப்புகள் வெற்றிகரமாக சேமிக்கப்பட்டன!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('அமைப்புகளை சேமிப்பதில் பிழை ஏற்பட்டது: $e'),
          backgroundColor: Colors.red,
        ),
      );
      print('Error saving settings: $e');
    } finally {
      setState(() { _isLoading = false; }); // Stop loading indicator
    }
  }
}
