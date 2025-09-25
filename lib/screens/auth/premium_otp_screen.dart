import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../theme/premium_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/premium/premium_button.dart';
import '../../widgets/premium/premium_card.dart';
import 'premium_campus_id_screen.dart';

class PremiumOTPScreen extends StatefulWidget {
  final String email;

  const PremiumOTPScreen({
    super.key,
    required this.email,
  });

  @override
  State<PremiumOTPScreen> createState() => _PremiumOTPScreenState();
}

class _PremiumOTPScreenState extends State<PremiumOTPScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    6,
    (index) => FocusNode(),
  );
  
  int _resendTimer = 30;
  bool _isResending = false;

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
    _startResendTimer();
  }

  @override
  void dispose() {
    _animationController.dispose();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() {
          _resendTimer--;
        });
        return _resendTimer > 0;
      }
      return false;
    });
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
                  
                  // OTP Input
                  _buildOTPInput(),
                  
                  const SizedBox(height: PremiumTheme.spacingXL),
                  
                  // Verify Button
                  _buildVerifyButton(),
                  
                  const SizedBox(height: PremiumTheme.spacingL),
                  
                  // Resend OTP
                  _buildResendOTP(),
                  
                  const SizedBox(height: PremiumTheme.spacingXL),
                  
                  // Test OTP
                  _buildTestOTP(),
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
            gradient: PremiumTheme.emeraldGradient,
            borderRadius: BorderRadius.circular(15),
            boxShadow: PremiumTheme.cardShadow,
          ),
          child: const Icon(
            Icons.security,
            size: 30,
            color: PremiumTheme.white,
          ),
        ).animate().scale(
          duration: PremiumTheme.mediumAnimation,
          curve: Curves.elasticOut,
        ),
        
        const SizedBox(height: PremiumTheme.spacingL),
        
        Text(
          'Verify OTP',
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
          'We\'ve sent a 6-digit code to',
          style: PremiumTheme.bodyLarge.copyWith(
            color: PremiumTheme.mediumGrey,
          ),
        ).animate().fadeIn(
          delay: const Duration(milliseconds: 400),
          duration: PremiumTheme.mediumAnimation,
        ),
        
        const SizedBox(height: PremiumTheme.spacingXS),
        
        Text(
          widget.email,
          style: PremiumTheme.bodyLarge.copyWith(
            color: PremiumTheme.primaryBlue,
            fontWeight: FontWeight.w600,
          ),
        ).animate().fadeIn(
          delay: const Duration(milliseconds: 600),
          duration: PremiumTheme.mediumAnimation,
        ),
      ],
    );
  }

  Widget _buildOTPInput() {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter OTP',
            style: PremiumTheme.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: PremiumTheme.spacingL),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(6, (index) {
              return _buildOTPDigit(index);
            }),
          ),
        ],
      ),
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 800),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildOTPDigit(int index) {
    return Container(
      width: 45,
      height: 55,
      decoration: BoxDecoration(
        color: PremiumTheme.lightGrey,
        borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
        border: Border.all(
          color: _otpControllers[index].text.isNotEmpty
              ? PremiumTheme.primaryBlue
              : PremiumTheme.mediumGrey.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: TextFormField(
        controller: _otpControllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: PremiumTheme.titleLarge.copyWith(
          fontWeight: FontWeight.w600,
        ),
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
        onChanged: (value) {
          setState(() {});
          if (value.isNotEmpty) {
            if (index < 5) {
              _focusNodes[index + 1].requestFocus();
            } else {
              _focusNodes[index].unfocus();
            }
          } else if (index > 0) {
            _focusNodes[index - 1].requestFocus();
          }
        },
      ),
    ).animate().scale(
      delay: Duration(milliseconds: 1000 + (index * 100)),
      duration: PremiumTheme.fastAnimation,
      curve: Curves.elasticOut,
    );
  }

  Widget _buildVerifyButton() {
    final otp = _otpControllers.map((e) => e.text).join();
    final isOTPComplete = otp.length == 6;
    
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return PremiumButton(
          text: 'Verify OTP',
          type: isOTPComplete 
              ? PremiumButtonType.emerald 
              : PremiumButtonType.outline,
          onPressed: isOTPComplete && !authProvider.isLoading 
              ? _verifyOTP 
              : null,
          isLoading: authProvider.isLoading,
          icon: Icons.check_circle,
        ).animate().fadeIn(
          delay: const Duration(milliseconds: 1200),
          duration: PremiumTheme.mediumAnimation,
        );
      },
    );
  }

  Widget _buildResendOTP() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Didn\'t receive the code? ',
          style: PremiumTheme.bodyMedium.copyWith(
            color: PremiumTheme.mediumGrey,
          ),
        ),
        if (_resendTimer > 0)
          Text(
            'Resend in ${_resendTimer}s',
            style: PremiumTheme.bodyMedium.copyWith(
              color: PremiumTheme.primaryBlue,
              fontWeight: FontWeight.w600,
            ),
          )
        else
          TextButton(
            onPressed: _isResending ? null : _resendOTP,
            child: _isResending
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        PremiumTheme.primaryBlue,
                      ),
                    ),
                  )
                : Text(
                    'Resend OTP',
                    style: PremiumTheme.bodyMedium.copyWith(
                      color: PremiumTheme.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
      ],
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 1400),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildTestOTP() {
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
            'Test OTP',
            style: PremiumTheme.titleMedium.copyWith(
              color: PremiumTheme.warningOrange,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: PremiumTheme.spacingXS),
          Text(
            'Use 123456 to continue',
            style: PremiumTheme.bodySmall.copyWith(
              color: PremiumTheme.mediumGrey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: PremiumTheme.spacingM),
          PremiumButton(
            text: 'Use Test OTP',
            type: PremiumButtonType.outline,
            onPressed: _useTestOTP,
            isFullWidth: true,
            textStyle: PremiumTheme.labelMedium.copyWith(
              color: PremiumTheme.warningOrange,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 1600),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  void _verifyOTP() async {
    final otp = _otpControllers.map((e) => e.text).join();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    final success = await authProvider.verifyOTP(otp);
    
    if (success && mounted) {
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const PremiumCampusIdScreen(),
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

  void _resendOTP() async {
    setState(() {
      _isResending = true;
    });
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.sendOTP(widget.email);
    
    setState(() {
      _isResending = false;
      _resendTimer = 30;
    });
    
    _startResendTimer();
  }

  void _useTestOTP() {
    for (int i = 0; i < 6; i++) {
      _otpControllers[i].text = '123456'[i];
    }
    setState(() {});
    _verifyOTP();
  }
}
