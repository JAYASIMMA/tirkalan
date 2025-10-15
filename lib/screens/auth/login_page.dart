import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Add this import

// Blue Theme Colors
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

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _rememberMe = false;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _checkIfUserIsLoggedIn(); // Check if user is already logged in
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
    ));
    
    _animationController.forward();
  }

  // Check if user is already logged in
  Future<void> _checkIfUserIsLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    
    if (isLoggedIn) {
      // User is already logged in, navigate to home page
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    }
  }

  // Save user session locally
  Future<void> _saveUserSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userId', user.uid);
    await prefs.setString('userEmail', user.email ?? '');
    await prefs.setString('displayName', user.displayName ?? '');
    await prefs.setString('photoUrl', user.photoURL ?? '');
  }

  // Clear user session
  Future<void> _clearUserSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              BlueTheme.backgroundBlue,
              Colors.white,
              BlueTheme.cardBlue.withOpacity(0.3),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),
                      _buildHeader(),
                      const SizedBox(height: 50),
                      _buildLoginForm(),
                      const SizedBox(height: 30),
                      _buildLoginButton(),
                      const SizedBox(height: 20),
                      _buildForgotPassword(),
                      const SizedBox(height: 30),
                      _buildDivider(),
                      const SizedBox(height: 20),
                      _buildSocialButtons(),
                      const SizedBox(height: 40),
                      _buildSignUpRedirect(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return FadeInDown(
      duration: const Duration(milliseconds: 800),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  BlueTheme.gradientStart,
                  BlueTheme.gradientEnd,
                ],
              ),
              borderRadius: BorderRadius.circular(35),
              boxShadow: [
                BoxShadow(
                  color: BlueTheme.lightBlue.withOpacity(0.4),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.login_rounded,
              size: 60,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'மீண்டும் வரவேற்கிறோம்',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E40AF),
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'தமிழ் கலாச்சாரத்துடன் தொடர்ந்து இணையுங்கள்',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return FadeInUp(
      duration: const Duration(milliseconds: 1000),
      delay: const Duration(milliseconds: 200),
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: BlueTheme.lightBlue.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(
                controller: _emailController,
                label: 'மின்னஞ்சல்',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _passwordController,
                label: 'கடவுச்சொல்',
                icon: Icons.lock_outline,
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: BlueTheme.lightBlue,
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                validator: _validatePassword,
              ),
              const SizedBox(height: 16),
              _buildRememberMeCheckbox(),
            ],
          ),
        ),
      ),
    );
  }

  // Enhanced Email Validation
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'மின்னஞ்சல் அவசியம்';
    }
    
    // Remove spaces and convert to lowercase
    final email = value.trim().toLowerCase();
    
    // Check for basic email format
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(email)) {
      return 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்';
    }
    
    // Check for common invalid patterns
    if (email.startsWith('.') || email.endsWith('.') || 
        email.contains('..') || email.contains('@.') || email.contains('.@')) {
      return 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்';
    }
    
    // Check minimum length
    if (email.length < 5) {
      return 'மின்னஞ்சல் மிகவும் குறுகியது';
    }
    
    // Check maximum length
    if (email.length > 254) {
      return 'மின்னஞ்சல் மிகவும் நீளமானது';
    }
    
    return null;
  }

  // Enhanced Password Validation
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'கடவுச்சொல் உள்ளிடவும்';
    }
    
    // Check minimum length
    if (value.length < 6) {
      return 'கடவுச்சொல் குறைந்தது 6 எழுத்துகள் இருக்க வேண்டும்';
    }
    
    // Check maximum length
    if (value.length > 128) {
      return 'கடவுச்சொல் மிகவும் நீளமானது';
    }
    
    // Check for whitespace at beginning or end
    if (value != value.trim()) {
      return 'கடவுச்சொல் முன்னும் பின்னும் இடைவெளி இருக்கக்கூடாது';
    }
    
    return null;
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Colors.grey[600],
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [BlueTheme.lightBlue, BlueTheme.accentBlue],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: BlueTheme.backgroundBlue.withOpacity(0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: BlueTheme.accentBlue.withOpacity(0.3),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: BlueTheme.lightBlue,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildRememberMeCheckbox() {
    return Row(
      children: [
        Transform.scale(
          scale: 1.1,
          child: Checkbox(
            value: _rememberMe,
            onChanged: (value) => setState(() => _rememberMe = value ?? false),
            activeColor: BlueTheme.lightBlue,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
        Text(
          'என்னை நினைவில் வைத்துக் கொள்',
          style: TextStyle(
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginButton() {
    return FadeInUp(
      duration: const Duration(milliseconds: 800),
      delay: const Duration(milliseconds: 400),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [BlueTheme.gradientStart, BlueTheme.gradientEnd],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: BlueTheme.lightBlue.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _isLoading ? null : _handleLogin,
            child: Container(
              alignment: Alignment.center,
              child: _isLoading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'உள்நுழைகிறது...',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  : const Text(
                      'உள்நுழையவும்',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForgotPassword() {
    return FadeInUp(
      duration: const Duration(milliseconds: 800),
      delay: const Duration(milliseconds: 500),
      child: TextButton(
        onPressed: _showForgotPasswordDialog,
        style: TextButton.styleFrom(
          foregroundColor: BlueTheme.lightBlue,
        ),
        child: const Text(
          'கடவுச்சொல் மறந்துவிட்டதா?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.grey[300])),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'அல்லது',
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(child: Divider(color: Colors.grey[300])),
      ],
    );
  }

  Widget _buildSocialButtons() {
    return FadeInUp(
      duration: const Duration(milliseconds: 800),
      delay: const Duration(milliseconds: 600),
      child: Row(
        children: [
          Expanded(
            child: _buildSocialButton(
              icon: Icons.g_mobiledata, // Using a generic G icon
              label: 'Google',
              color: Colors.red,
              onPressed: _loginWithGoogle,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildSocialButton(
              icon: Icons.phone,
              label: 'Phone',
              color: Colors.green,
              onPressed: _loginWithPhone,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignUpRedirect() {
    return FadeInUp(
      duration: const Duration(milliseconds: 800),
      delay: const Duration(milliseconds: 800),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'கணக்கு இல்லையா? ',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pushReplacementNamed(context, '/signup'),
            style: TextButton.styleFrom(
              foregroundColor: BlueTheme.lightBlue,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text(
              'பதிவு செய்யவும்',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Simplified Login Handler - No Email Verification Required
  Future<void> _handleLogin() async {
    // Hide keyboard
    FocusScope.of(context).unfocus();
    
    // Validate form first
    if (!_formKey.currentState!.validate()) {
      _showErrorSnackBar('தயவுசெய்து அனைத்து புலங்களையும் சரியாக நிரப்பவும்');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Get email and password
      final email = _emailController.text.trim().toLowerCase();
      final password = _passwordController.text;
      
      if (email.isEmpty || password.isEmpty) {
        throw Exception('மின்னஞ்சல் மற்றும் கடவுச்சொல் அவசியம்');
      }

      // Sign in with Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;

      // Success - Save user session locally
      await _saveUserSession(userCredential.user!);
      
      _showSuccessSnackBar('வெற்றிகரமாக உள்நுழைந்துள்ளீர்கள்!');
      
      // Clear form data for security (if remember me is off)
      if (!_rememberMe) {
        _emailController.clear();
        _passwordController.clear();
      }
      
      // Navigate to home page
      Navigator.pushReplacementNamed(context, '/home');

    } on FirebaseAuthException catch (e) {
      String errorMessage = _getFirebaseErrorMessage(e.code);
      _showErrorSnackBar(errorMessage);
      
      // Log error for debugging (remove in production)
      debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
      
    } catch (e) {
      _showErrorSnackBar('உள்நுழைவில் பிழை ஏற்பட்டது. மீண்டும் முயற்சி செய்யவும்.');
      debugPrint('Login Error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getFirebaseErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'இந்த மின்னஞ்சல் பதிவு செய்யப்படவில்லை. பதிவு செய்யவும்.';
      case 'wrong-password':
        return 'தவறான கடவுச்சொல். மீண்டும் முயற்சி செய்யவும்.';
      case 'invalid-email':
        return 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்.';
      case 'user-disabled':
        return 'இந்த கணக்கு முடக்கப்பட்டுள்ளது. ஆதரவை தொடர்பு கொள்ளவும்.';
      case 'too-many-requests':
        return 'பல முயற்சிகள். சிறிது நேரம் கழித்து முயற்சி செய்யவும்.';
      case 'network-request-failed':
        return 'இணைய இணைப்பு பிழை. மீண்டும் முயற்சி செய்யவும்.';
      case 'invalid-credential': // Generic error for invalid combination
        return 'தவறான மின்னஞ்சல் அல்லது கடவுச்சொல்.';
      case 'operation-not-allowed':
        return 'மின்னஞ்சல் உள்நுழைவு இயக்கப்படவில்லை.';
      case 'weak-password':
        return 'கடவுச்சொல் மிகவும் பலவீனமானது.';
      case 'account-exists-with-different-credential':
        return 'இந்த மின்னஞ்சலுடன் ஏற்கனவே வேறு ஒரு கணக்கு உள்ளது. வேறு உள்நுழைவு முறையைப் பயன்படுத்தவும்.';
      default:
        return 'உள்நுழைவில் பிழை ஏற்பட்டது. மீண்டும் முயற்சி செய்யவும்.';
    }
  }

  void _showForgotPasswordDialog() {
    final emailController = TextEditingController(text: _emailController.text.trim());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'கடவுச்சொல் மீட்டமைப்பு',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E40AF),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'கடவுச்சொல் மீட்டமைப்பு இணைப்பு அனுப்ப உங்கள் மின்னஞ்சலை உள்ளிடவும்.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'மின்னஞ்சல்',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.email_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ரத்து'),
          ),
          ElevatedButton(
            onPressed: () => _sendPasswordReset(emailController.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: BlueTheme.lightBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('அனுப்பு', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _sendPasswordReset(String email) async {
    if (email.trim().isEmpty) {
      _showErrorSnackBar('மின்னஞ்சல் முகவரியை உள்ளிடவும்');
      return;
    }
    
    // Validate email format
    if (_validateEmail(email) != null) {
      _showErrorSnackBar('சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்');
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim().toLowerCase());
      if (mounted) Navigator.pop(context); // Dismiss dialog
      _showSuccessSnackBar('கடவுச்சொல் மீட்டமைப்பு இணைப்பு அனுப்பப்பட்டது!');
    } on FirebaseAuthException catch (e) {
      if (mounted) Navigator.pop(context); // Dismiss dialog
      if (e.code == 'user-not-found') {
        _showErrorSnackBar('இந்த மின்னஞ்சல் பதிவு செய்யப்படவில்லை');
      } else {
        _showErrorSnackBar('பிழை ஏற்பட்டது. மீண்டும் முயற்சி செய்யவும்');
      }
    } catch (e) {
      if (mounted) Navigator.pop(context); // Dismiss dialog
      _showErrorSnackBar('பிழை ஏற்பட்டது. மீண்டும் முயற்சி செய்யவும்');
    }
  }

  Future<void> _loginWithGoogle() async {
    setState(() => _isLoading = true);
    
    try {
      // 1. Create a new GoogleSignIn instance
      final GoogleSignIn googleSignIn = GoogleSignIn();

      // 2. Trigger the Google authentication flow
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      // If the user cancels the sign-in, googleUser will be null
      if (googleUser == null) {
        _showInfoSnackBar('Google உள்நுழைவு ரத்து செய்யப்பட்டது.');
        if (mounted) {
          setState(() => _isLoading = false); // IMPORTANT: Reset loading state on cancellation
        }
        return;
      }

      // 3. Obtain the authentication details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // 4. Create a new credential for Firebase using Google's tokens
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 5. Sign in with Firebase using the credential
      final UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);

      if (!mounted) return;

      // Success - Save user session locally
      if (userCredential.user != null) {
        await _saveUserSession(userCredential.user!);
        _showSuccessSnackBar('வெற்றிகரமாக உள்நுழைந்துள்ளீர்கள்: ${userCredential.user!.displayName ?? 'பயனர்'}');
        Navigator.pushReplacementNamed(context, '/home');
      }

    } on FirebaseAuthException catch (e) {
      // Use the existing error message function for Firebase specific errors
      String errorMessage = _getFirebaseErrorMessage(e.code);
      _showErrorSnackBar('Google உள்நுழைவில் பிழை: $errorMessage');
      debugPrint('Google Sign In Firebase Error: ${e.code} - ${e.message}');
    } catch (e) {
      // Catch any other exceptions during the process (e.g., network issues, Google Sign-In misconfiguration)
      _showErrorSnackBar('Google உள்நுழைவில் பிழை ஏற்பட்டது. மீண்டும் முயற்சி செய்யவும்.');
      debugPrint('Google Sign In Error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loginWithPhone() async {
    _showInfoSnackBar('மொபைல் உள்நுழைவு விரைவில் கிடைக்கும்...');
    // TODO: Implement Phone Sign In
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showInfoSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: BlueTheme.lightBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}