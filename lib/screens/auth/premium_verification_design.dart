import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/premium_theme.dart';

class PremiumVerificationDesign extends StatefulWidget {
  const PremiumVerificationDesign({super.key});

  @override
  State<PremiumVerificationDesign> createState() => _PremiumVerificationDesignState();
}

class _PremiumVerificationDesignState extends State<PremiumVerificationDesign> {
  final List<TextEditingController> _controllers = List.generate(
    4,
    (index) => TextEditingController(),
  );
  
  int _resendTimer = 50;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill with example values
    _controllers[0].text = '2';
    _controllers[1].text = '0';
    _controllers[2].text = '1';
    _controllers[3].text = '5';
    
    _startResendTimer();
  }

  void _startResendTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() {
          _resendTimer--;
          if (_resendTimer <= 0) {
            _canResend = true;
          }
        });
        if (_resendTimer <= 0) {
          return false; // Stop the timer
        }
      }
      return _resendTimer > 0;
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A), // Dark background
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Header
              const Text(
                'Verification',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'SF Pro Display',
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Subtitle
              RichText(
                text: const TextSpan(
                  text: 'We have sent a code to your email ',
                  style: TextStyle(
                    color: Color(0xFFB0B0B0),
                    fontSize: 16,
                    fontFamily: 'SF Pro Text',
                  ),
                  children: [
                    TextSpan(
                      text: 'example@gmail.com',
                      style: TextStyle(
                        color: Colors.blue,
                        fontSize: 16,
                        fontFamily: 'SF Pro Text',
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Verification code input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(4, (index) {
                  return Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF404040),
                        width: 1,
                      ),
                    ),
                    child: TextField(
                      controller: _controllers[index],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'SF Pro Display',
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        counterText: '',
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  );
                }),
              ),
              
              const SizedBox(height: 24),
              
              // Resend timer
              Center(
                child: GestureDetector(
                  onTap: _canResend ? () {
                    setState(() {
                      _resendTimer = 50;
                      _canResend = false;
                    });
                    _startResendTimer();
                  } : null,
                  child: Text(
                    _canResend ? 'Resend' : 'Resend in ${_resendTimer}sec',
                    style: TextStyle(
                      color: _canResend ? Colors.orange : const Color(0xFFB0B0B0),
                      fontSize: 14,
                      fontFamily: 'SF Pro Text',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Verify button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    // Handle verification
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'VERIFY',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'SF Pro Text',
                    ),
                  ),
                ),
              ).animate().scale(
                delay: const Duration(milliseconds: 200),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutBack,
              ),
              
              const Spacer(),
              
              // Numeric keyboard
              _buildNumericKeyboard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumericKeyboard() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Row 1: 1, 2, 3
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['1', '2', '3'].map((number) {
              return _buildKeyButton(number);
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Row 2: 4, 5, 6
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['4', '5', '6'].map((number) {
              return _buildKeyButton(number);
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Row 3: 7, 8, 9
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['7', '8', '9'].map((number) {
              return _buildKeyButton(number);
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Row 4: Backspace, 0, Check
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildKeyButton('⌫', isSpecial: true),
              _buildKeyButton('0'),
              _buildKeyButton('✓', isSpecial: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKeyButton(String text, {bool isSpecial = false}) {
    return GestureDetector(
      onTap: () {
        // Handle key press
      },
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: isSpecial ? const Color(0xFF404040) : const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: isSpecial ? 20 : 24,
              fontWeight: FontWeight.w500,
              fontFamily: 'SF Pro Display',
            ),
          ),
        ),
      ),
    );
  }
}
