import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../theme/premium_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/premium/premium_button.dart';
import '../../widgets/premium/premium_card.dart';
import '../student/premium_student_main_screen.dart';

class PremiumCampusIdScreen extends StatefulWidget {
  const PremiumCampusIdScreen({super.key});

  @override
  State<PremiumCampusIdScreen> createState() => _PremiumCampusIdScreenState();
}

class _PremiumCampusIdScreenState extends State<PremiumCampusIdScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  final _campusIdController = TextEditingController();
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
    _campusIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumTheme.lightGrey,
      appBar: AppBar(
        backgroundColor: PremiumTheme.white,
        foregroundColor: PremiumTheme.charcoal,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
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
                  const SizedBox(height: PremiumTheme.spacingXL),
                  
                  // Header
                  _buildHeader(),
                  
                  const SizedBox(height: PremiumTheme.spacingXXL),
                  
                  // Campus ID Form
                  _buildCampusIdForm(),
                  
                  const SizedBox(height: PremiumTheme.spacingXL),
                  
                  // Test Campus ID
                  _buildTestCampusId(),
                  
                  const SizedBox(height: PremiumTheme.spacingXL),
                  
                  // Info Card
                  _buildInfoCard(),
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
        // Icon
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: PremiumTheme.goldGradient,
            borderRadius: BorderRadius.circular(15),
            boxShadow: PremiumTheme.cardShadow,
          ),
          child: const Icon(
            Icons.school,
            size: 30,
            color: PremiumTheme.white,
          ),
        ).animate().scale(
          duration: PremiumTheme.mediumAnimation,
          curve: Curves.elasticOut,
        ),
        
        const SizedBox(height: PremiumTheme.spacingL),
        
        Text(
          'Campus ID Verification',
          style: PremiumTheme.displaySmall.copyWith(
            color: PremiumTheme.charcoal,
            fontWeight: FontWeight.w800,
          ),
        ).animate().fadeIn(
          delay: const Duration(milliseconds: 200),
          duration: PremiumTheme.mediumAnimation,
        ),
        
        const SizedBox(height: PremiumTheme.spacingS),
        
        Text(
          'Enter your campus ID to complete verification',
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

  Widget _buildCampusIdForm() {
    return PremiumCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Campus ID',
              style: PremiumTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            
            const SizedBox(height: PremiumTheme.spacingM),
            
            // Campus ID Input
            TextFormField(
              controller: _campusIdController,
              decoration: InputDecoration(
                labelText: 'Enter your Campus ID',
                hintText: 'e.g., STU2024001',
                prefixIcon: const Icon(Icons.badge_outlined),
                suffixIcon: _campusIdController.text.isNotEmpty
                    ? Icon(
                        Icons.check_circle,
                        color: PremiumTheme.successGreen,
                      )
                    : null,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your Campus ID';
                }
                if (value.length < 8) {
                  return 'Campus ID must be at least 8 characters';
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
            
            // Verify Button
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                return PremiumButton(
                  text: 'Verify Campus ID',
                  type: PremiumButtonType.gold,
                  onPressed: authProvider.isLoading ? null : _verifyCampusId,
                  isLoading: authProvider.isLoading,
                  icon: Icons.verified_user,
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

  Widget _buildTestCampusId() {
    return PremiumCard(
      backgroundColor: PremiumTheme.warningOrange.withOpacity(0.1),
      child: Column(
        children: [
          Icon(
            Icons.flash_on,
            color: PremiumTheme.warningOrange,
            size: 28,
          ),
          const SizedBox(height: PremiumTheme.spacingS),
          Text(
            'Test Campus ID',
            style: PremiumTheme.titleMedium.copyWith(
              color: PremiumTheme.warningOrange,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: PremiumTheme.spacingXS),
          Text(
            'Use STU2024001 to continue',
            style: PremiumTheme.bodySmall.copyWith(
              color: PremiumTheme.mediumGrey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: PremiumTheme.spacingM),
          PremiumButton(
            text: 'Use Test ID',
            type: PremiumButtonType.outline,
            onPressed: _useTestCampusId,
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

  Widget _buildInfoCard() {
    return PremiumCard(
      backgroundColor: PremiumTheme.primaryBlue.withOpacity(0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: PremiumTheme.primaryBlue,
                size: 24,
              ),
              const SizedBox(width: PremiumTheme.spacingS),
              Text(
                'Campus ID Information',
                style: PremiumTheme.titleMedium.copyWith(
                  color: PremiumTheme.primaryBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: PremiumTheme.spacingM),
          
          Text(
            'Your Campus ID is used to verify your student/staff status and access campus-specific features.',
            style: PremiumTheme.bodyMedium.copyWith(
              color: PremiumTheme.primaryBlue.withOpacity(0.8),
            ),
          ),
          
          const SizedBox(height: PremiumTheme.spacingS),
          
          Text(
            'Format: STU/STAFF + Year + Number (e.g., STU2024001)',
            style: PremiumTheme.bodySmall.copyWith(
              color: PremiumTheme.primaryBlue.withOpacity(0.7),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 1200),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  void _verifyCampusId() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final campusId = _campusIdController.text.trim();
      
      final success = await authProvider.verifyCampusId(campusId);
      
      if (success && mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const PremiumStudentMainScreen(),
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
          (route) => false,
        );
      }
    }
  }

  void _useTestCampusId() {
    _campusIdController.text = 'STU2024001';
    setState(() {});
    _verifyCampusId();
  }
}
