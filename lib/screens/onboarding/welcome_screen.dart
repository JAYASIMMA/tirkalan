/*
 * Tamil Language Learning App - Welcome Screen
 * Copyright (c) 2024 Jayasimma D
 * All rights reserved.
 */

import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

// Blue Theme Class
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

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _onboardingPages = [
    OnboardingData(
      title: 'தமிழ் மொழி கற்றல் மையம்',
      subtitle: 'Tamil Language Learning Hub',
      description: 'தமிழ் மொழியின் அனைத்து அம்சங்களையும் கற்று, பயன்படுத்தி, பகிர்ந்து கொள்ள வடிவமைக்கப்பட்ட ஒரு முழுமையான செயலி.',
      englishDesc: 'A comprehensive app to learn, use, and share all aspects of the Tamil language.',
      icon: Icons.language,
      gradient: const [BlueTheme.lightBlue, BlueTheme.primaryBlue],
    ),
    OnboardingData(
      title: 'திருக்குறள் & சங்க இலக்கியம்',
      subtitle: 'Thirukkural & Classical Literature',
      description: 'திருக்குறள், சங்க இலக்கியம் மற்றும் தமிழின் பழமையான நூல்களை எளிதில் படித்து புரிந்து கொள்ளுங்கள்.',
      englishDesc: 'Read and understand Thirukkural, Sangam literature, and ancient Tamil texts easily.',
      icon: Icons.book,
      gradient: const [BlueTheme.accentBlue, BlueTheme.darkBlue],
    ),
    OnboardingData(
      title: 'தமிழ் வைத்தியம் & கல்வி',
      subtitle: 'Tamil Medicine & Education',
      description: 'பாரம்பரிய தமிழ் மருத்துவம் மற்றும் கல்வி வளர்ச்சிக்கான வளங்களை அறிந்து கொள்ளுங்கள்.',
      englishDesc: 'Discover traditional Tamil medicine and educational resources for growth.',
      icon: Icons.healing,
      gradient: const [Color(0xFF10B981), Color(0xFF059669)],
    ),
    OnboardingData(
      title: 'வலைப்பதிவு & AI கருவிகள்',
      subtitle: 'Blogging & AI Tools',
      description: 'தமிழில் வலைப்பதிவு எழுதுங்கள், AI கருவிகளுடன் OCR ஸ்கேனர் மற்றும் ஆவணம் உருவாக்கம் செய்யுங்கள்.',
      englishDesc: 'Write Tamil blogs, use AI tools with OCR scanner and document creation features.',
      icon: Icons.auto_awesome,
      gradient: const [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Calculate screen dimensions for responsive sizing
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Base font size multiplier (increased for larger text)
    final baseFontSize = (screenWidth + screenHeight) / 70; // Changed from /100 to /70

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              BlueTheme.backgroundBlue,
              Color(0xFFF8FAFC),
              BlueTheme.cardBlue,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top Header
              Padding(
                padding: EdgeInsets.all(screenWidth * 0.05),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Logo/Icon
                    FadeInLeft(
                      duration: const Duration(milliseconds: 800),
                      child: Container(
                        width: screenWidth * 0.12,
                        height: screenWidth * 0.12,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _onboardingPages[_currentPage].gradient,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _onboardingPages[_currentPage].gradient[0].withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.translate,
                          color: Colors.white,
                          size: baseFontSize * 1.4,
                        ),
                      ),
                    ),
                    // Skip Button
                    FadeInRight(
                      duration: const Duration(milliseconds: 800),
                      child: TextButton(
                        onPressed: () => _navigateToLogin(),
                        child: Text(
                          'தவிர்',
                          style: TextStyle(
                            fontFamily: 'HindMadurai',
                            color: BlueTheme.primaryBlue,
                            fontSize: baseFontSize * 0.9, // Increased from 0.8
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Page View Content
              Expanded(
                flex: 4,
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: _onboardingPages.length,
                  itemBuilder: (context, index) {
                    return _buildOnboardingPage(_onboardingPages[index], baseFontSize);
                  },
                ),
              ),

              // Page Indicator
              FadeInUp(
                duration: const Duration(milliseconds: 600),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _onboardingPages.length,
                      (index) => _buildDot(index),
                    ),
                  ),
                ),
              ),

              // Bottom Buttons
              Padding(
                padding: EdgeInsets.all(screenWidth * 0.05),
                child: Column(
                  children: [
                    // Main Action Button
                    FadeInUp(
                      delay: const Duration(milliseconds: 200),
                      duration: const Duration(milliseconds: 600),
                      child: SizedBox(
                        width: double.infinity,
                        height: screenHeight * 0.07,
                        child: ElevatedButton(
                          onPressed: _currentPage == _onboardingPages.length - 1
                              ? () => _navigateToLogin()
                              : () => _nextPage(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _onboardingPages[_currentPage].gradient[0],
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 8,
                            shadowColor: _onboardingPages[_currentPage].gradient[0].withOpacity(0.3),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _currentPage == _onboardingPages.length - 1
                                    ? 'தொடங்குங்கள்'
                                    : 'அடுத்தது',
                                style: TextStyle(
                                  fontFamily: 'HindMadurai',
                                  fontSize: baseFontSize * 1.0, // Increased from 0.9
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: baseFontSize * 0.4),
                              Icon(
                                _currentPage == _onboardingPages.length - 1
                                    ? Icons.rocket_launch
                                    : Icons.arrow_forward,
                                size: baseFontSize,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: screenHeight * 0.015),

                    // Secondary Action
                    if (_currentPage == _onboardingPages.length - 1)
                      FadeInUp(
                        delay: const Duration(milliseconds: 400),
                        duration: const Duration(milliseconds: 600),
                        child: TextButton(
                          onPressed: () => _navigateToSignUp(),
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontFamily: 'NotoSansTamil',
                                fontSize: baseFontSize * 0.8, // Increased from 0.7
                                color: BlueTheme.primaryBlue,
                              ),
                              children: [
                                const TextSpan(text: 'புதிய பயனரா? '),
                                TextSpan(
                                  text: 'பதிவு செய்யுங்கள்',
                                  style: TextStyle(
                                    color: BlueTheme.accentBlue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // Created by section
                    SizedBox(height: screenHeight * 0.025),
                    FadeInUp(
                      delay: const Duration(milliseconds: 600),
                      duration: const Duration(milliseconds: 600),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.015, 
                          horizontal: screenWidth * 0.05
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: BlueTheme.cardBlue,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.person,
                              size: baseFontSize * 0.9, // Increased from 0.8
                              color: BlueTheme.primaryBlue,
                            ),
                            SizedBox(width: baseFontSize * 0.4),
                            RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontFamily: 'NotoSansTamil',
                                  fontSize: baseFontSize * 0.7, // Increased from 0.6
                                  color: BlueTheme.primaryBlue,
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'உருவாக்கியவர்: ',
                                    style: TextStyle(fontWeight: FontWeight.normal),
                                  ),
                                  TextSpan(
                                    text: 'Jayasimma D',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: BlueTheme.accentBlue,
                                    ),
                                  ),
                                ],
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
        ),
      ),
    );
  }

  Widget _buildOnboardingPage(OnboardingData data, double baseFontSize) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.07),
      child: Column(
        children: [
          // Icon
          FadeInDown(
            duration: const Duration(milliseconds: 800),
            child: Container(
              width: MediaQuery.of(context).size.width * 0.3,
              height: MediaQuery.of(context).size.width * 0.3,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: data.gradient),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: data.gradient[0].withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                data.icon,
                size: baseFontSize * 3,
                color: Colors.white,
              ),
            ),
          ),

          SizedBox(height: baseFontSize * 2),

          // Tamil Title
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            duration: const Duration(milliseconds: 800),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                data.title,
                style: TextStyle(
                  fontFamily: 'HindMadurai',
                  fontSize: baseFontSize * 1.6, // Increased from 1.4
                  fontWeight: FontWeight.bold,
                  color: BlueTheme.primaryBlue,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          SizedBox(height: baseFontSize * 0.4),

          // English Subtitle
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            duration: const Duration(milliseconds: 800),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                data.subtitle,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: baseFontSize * 0.9, // Increased from 0.8
                  fontWeight: FontWeight.w600,
                  color: data.gradient[0],
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          SizedBox(height: baseFontSize * 1.5),

          // Tamil Description - SIGNIFICANTLY INCREASED
          FadeInUp(
            delay: const Duration(milliseconds: 600),
            duration: const Duration(milliseconds: 800),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.9,
              ),
              child: Text(
                data.description,
                style: TextStyle(
                  fontFamily: 'NotoSansTamil',
                  fontSize: baseFontSize * 1.1, // Increased from 0.9
                  color: BlueTheme.darkBlue,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),

          SizedBox(height: baseFontSize * 0.8),

          // English Description - SIGNIFICANTLY INCREASED
          FadeInUp(
            delay: const Duration(milliseconds: 800),
            duration: const Duration(milliseconds: 800),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.9,
              ),
              child: Text(
                data.englishDesc,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: baseFontSize * 1.0, // Increased from 0.8
                  color: BlueTheme.primaryBlue,
                  height: 1.5,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: _currentPage == index ? 24 : 8,
      height: 8,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: _currentPage == index
            ? _onboardingPages[_currentPage].gradient[0]
            : BlueTheme.cardBlue,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _navigateToLogin() {
    Navigator.pushNamed(context, '/login');
  }

  void _navigateToSignUp() {
    Navigator.pushNamed(context, '/signup');
  }
}

// Data Model for Onboarding
class OnboardingData {
  final String title;
  final String subtitle;
  final String description;
  final String englishDesc;
  final IconData icon;
  final List<Color> gradient;

  OnboardingData({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.englishDesc,
    required this.icon,
    required this.gradient,
  });
}