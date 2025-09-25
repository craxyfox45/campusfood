import 'package:flutter/material.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../widgets/premium/premium_button.dart';

class PremiumHelpSupportScreen extends StatefulWidget {
  const PremiumHelpSupportScreen({super.key});

  @override
  State<PremiumHelpSupportScreen> createState() => _PremiumHelpSupportScreenState();
}

class _PremiumHelpSupportScreenState extends State<PremiumHelpSupportScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumTheme.lightGrey,
      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: PremiumTheme.primaryBlue,
        foregroundColor: PremiumTheme.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(PremiumTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Contact Information
            _buildContactInfo(),
            
            const SizedBox(height: PremiumTheme.spacingXL),
            
            // FAQ Section
            _buildFAQSection(),
            
            const SizedBox(height: PremiumTheme.spacingXL),
            
            // Contact Form
            _buildContactForm(),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Get in Touch',
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: PremiumTheme.spacingM),
        
        _buildContactCard(
          icon: Icons.phone,
          title: 'Phone Support',
          subtitle: 'Call us for immediate assistance',
          action: '+1-555-CAMPUS',
          onTap: () => _makePhoneCall('+1-555-CAMPUS'),
        ),
        
        const SizedBox(height: PremiumTheme.spacingM),
        
        _buildContactCard(
          icon: Icons.email,
          title: 'Email Support',
          subtitle: 'Send us an email',
          action: 'support@campusfood.edu',
          onTap: () => _sendEmail('support@campusfood.edu'),
        ),
        
        const SizedBox(height: PremiumTheme.spacingM),
        
        _buildContactCard(
          icon: Icons.location_on,
          title: 'Visit Us',
          subtitle: 'Student Services Center',
          action: 'Building A, Room 101',
          onTap: () => _showLocation(),
        ),
      ],
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String action,
    required VoidCallback onTap,
  }) {
    return PremiumCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: PremiumTheme.primaryBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Icon(
              icon,
              color: PremiumTheme.primaryBlue,
              size: 24,
            ),
          ),
          const SizedBox(width: PremiumTheme.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: PremiumTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: PremiumTheme.bodySmall.copyWith(
                    color: PremiumTheme.mediumGrey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  action,
                  style: PremiumTheme.bodyMedium.copyWith(
                    color: PremiumTheme.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            color: PremiumTheme.mediumGrey,
            size: 16,
          ),
        ],
      ),
    );
  }

  Widget _buildFAQSection() {
    final faqs = [
      {
        'question': 'How do I place an order?',
        'answer': 'Browse the menu, select items, add to cart, and proceed to checkout.',
      },
      {
        'question': 'How can I pay for my order?',
        'answer': 'You can pay using your wallet balance, credit card, or UPI.',
      },
      {
        'question': 'How do I add money to my wallet?',
        'answer': 'Go to Wallet section and tap "Top Up" to add money using various payment methods.',
      },
      {
        'question': 'Can I cancel my order?',
        'answer': 'Yes, you can cancel your order within 5 minutes of placing it.',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Frequently Asked Questions',
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: PremiumTheme.spacingM),
        ...faqs.map((faq) => _buildFAQCard(faq)).toList(),
      ],
    );
  }

  Widget _buildFAQCard(Map<String, dynamic> faq) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PremiumTheme.spacingM),
      child: PremiumCard(
        child: ExpansionTile(
          title: Text(
            faq['question'],
            style: PremiumTheme.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(PremiumTheme.spacingM),
              child: Text(
                faq['answer'],
                style: PremiumTheme.bodyMedium.copyWith(
                  color: PremiumTheme.mediumGrey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Send us a Message',
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: PremiumTheme.spacingM),
        
        PremiumCard(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Your Name',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: PremiumTheme.spacingM),
                
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: PremiumTheme.spacingM),
                
                TextFormField(
                  controller: _messageController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Message',
                    prefixIcon: const Icon(Icons.message_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your message';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: PremiumTheme.spacingL),
                
                PremiumButton(
                  text: 'Send Message',
                  onPressed: _sendMessage,
                  icon: Icons.send,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _makePhoneCall(String phoneNumber) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Calling $phoneNumber...'),
        backgroundColor: PremiumTheme.primaryBlue,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _sendEmail(String email) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening email to $email...'),
        backgroundColor: PremiumTheme.primaryBlue,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showLocation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Student Services Center'),
        content: const Text('Building A, Room 101\nOpen: 9:00 AM - 5:00 PM'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Message sent successfully! We\'ll get back to you soon.'),
          backgroundColor: PremiumTheme.successGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
      
      _nameController.clear();
      _emailController.clear();
      _messageController.clear();
    }
  }
}
