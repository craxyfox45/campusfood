import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../theme/premium_theme.dart';
import '../../constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/premium/premium_button.dart';
import '../../widgets/premium/premium_card.dart';
import 'premium_otp_screen.dart';
import '../student/premium_student_main_screen.dart';

class PremiumLoginScreen extends StatefulWidget {
  const PremiumLoginScreen({super.key});

  @override
  State<PremiumLoginScreen> createState() => _PremiumLoginScreenState();
}

class _PremiumLoginScreenState extends State<PremiumLoginScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: PremiumTheme.mediumAnimation,
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumTheme.lightGrey,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(PremiumTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: PremiumTheme.spacingXXL),
                  
                  // Header Section
                  _buildHeader(),
                  
                  const SizedBox(height: PremiumTheme.spacingXXL),
                  
                  // Login Form
                  _buildLoginForm(),
                  
                  const SizedBox(height: PremiumTheme.spacingXL),
                  
                  // Test Button
                  _buildTestButton(),
                  
                  const SizedBox(height: PremiumTheme.spacingXL),
                  
                  // Footer
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: PremiumTheme.primaryGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: PremiumTheme.elevatedShadow,
          ),
          child: const Icon(
            Icons.restaurant,
            size: 40,
            color: PremiumTheme.white,
          ),
        ).animate().scale(
          duration: PremiumTheme.mediumAnimation,
          curve: Curves.elasticOut,
        ),
        
        const SizedBox(height: PremiumTheme.spacingL),
        
        // Welcome Text
        Text(
          'Welcome Back!',
          style: PremiumTheme.displayMedium.copyWith(
            color: PremiumTheme.charcoal,
            fontWeight: FontWeight.w800,
          ),
        ).animate().fadeIn(
          delay: const Duration(milliseconds: 200),
          duration: PremiumTheme.mediumAnimation,
        ),
        
        const SizedBox(height: PremiumTheme.spacingS),
        
        Text(
          'Sign in to continue to your campus food experience',
          style: PremiumTheme.bodyLarge.copyWith(
            color: PremiumTheme.mediumGrey,
          ),
        ).animate().fadeIn(
          delay: const Duration(milliseconds: 400),
          duration: PremiumTheme.mediumAnimation,
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return PremiumCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter your email',
              style: PremiumTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            
            const SizedBox(height: PremiumTheme.spacingM),
            
            // Email Input
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email Address',
                hintText: 'Enter your campus email',
                prefixIcon: const Icon(Icons.email_outlined),
                suffixIcon: _emailController.text.isNotEmpty
                    ? Icon(
                        Icons.check_circle,
                        color: PremiumTheme.successGreen,
                      )
                    : null,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                }
                if (!value.contains('@')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
              onChanged: (value) {
                setState(() {});
              },
            ).animate().fadeIn(
              delay: const Duration(milliseconds: 600),
              duration: PremiumTheme.mediumAnimation,
            ),
            
            const SizedBox(height: PremiumTheme.spacingXL),
            
            // Send OTP Button
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                return PremiumButton(
                  text: 'Send OTP',
                  type: PremiumButtonType.gradient,
                  onPressed: authProvider.isLoading ? null : _sendOTP,
                  isLoading: authProvider.isLoading,
                  icon: Icons.send,
                ).animate().fadeIn(
                  delay: const Duration(milliseconds: 800),
                  duration: PremiumTheme.mediumAnimation,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestButton() {
    return PremiumCard(
      backgroundColor: PremiumTheme.warningOrange.withOpacity(0.1),
      child: Column(
        children: [
          Icon(
            Icons.flash_on,
            color: PremiumTheme.warningOrange,
            size: 32,
          ),
          const SizedBox(height: PremiumTheme.spacingS),
          Text(
            'Quick Test',
            style: PremiumTheme.titleMedium.copyWith(
              color: PremiumTheme.warningOrange,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: PremiumTheme.spacingXS),
          Text(
            'Skip login and go directly to the app',
            style: PremiumTheme.bodySmall.copyWith(
              color: PremiumTheme.mediumGrey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: PremiumTheme.spacingM),
          PremiumButton(
            text: 'Test App',
            type: PremiumButtonType.outline,
            onPressed: _testApp,
            isFullWidth: true,
            textStyle: PremiumTheme.labelMedium.copyWith(
              color: PremiumTheme.warningOrange,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 1000),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          'By continuing, you agree to our Terms of Service and Privacy Policy',
          style: PremiumTheme.bodySmall.copyWith(
            color: PremiumTheme.mediumGrey,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: PremiumTheme.spacingL),
        
        // University Info
        Container(
          padding: const EdgeInsets.all(PremiumTheme.spacingM),
          decoration: BoxDecoration(
            color: PremiumTheme.primaryBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          ),
          child: Column(
            children: [
              Text(
                AppConstants.universityName,
                style: PremiumTheme.titleSmall.copyWith(
                  color: PremiumTheme.primaryBlue,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: PremiumTheme.spacingXS),
              Text(
                AppConstants.instituteName,
                style: PremiumTheme.bodySmall.copyWith(
                  color: PremiumTheme.primaryBlue.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 1200),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  void _sendOTP() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final email = _emailController.text.trim();
      
      final success = await authProvider.sendOTP(email);
      
      if (success && mounted) {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                PremiumOTPScreen(email: email),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOutCubic,
                )),
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    }
  }

  void _testApp() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            PremiumStudentMainScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOutCubic,
              )),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }
}
