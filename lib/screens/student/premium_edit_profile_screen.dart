import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../widgets/premium/premium_button.dart';
import '../../providers/auth_provider.dart';
import '../../models/user.dart';

class PremiumEditProfileScreen extends StatefulWidget {
  const PremiumEditProfileScreen({super.key});

  @override
  State<PremiumEditProfileScreen> createState() => _PremiumEditProfileScreenState();
}

class _PremiumEditProfileScreenState extends State<PremiumEditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _campusIdController = TextEditingController();
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    
    if (user != null) {
      _nameController.text = user.name;
      _emailController.text = user.email;
      _phoneController.text = user.phone;
      _campusIdController.text = user.campusId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _campusIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumTheme.lightGrey,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: PremiumTheme.primaryBlue,
        foregroundColor: PremiumTheme.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveProfile,
            child: Text(
              'Save',
              style: PremiumTheme.bodyMedium.copyWith(
                color: PremiumTheme.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final user = authProvider.currentUser;
          
          if (user == null) {
            return const Center(
              child: Text('Please login first'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(PremiumTheme.spacingL),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Picture Section
                  _buildProfilePictureSection(),
                  
                  const SizedBox(height: PremiumTheme.spacingXL),
                  
                  // Personal Information
                  _buildPersonalInfoSection(),
                  
                  const SizedBox(height: PremiumTheme.spacingXL),
                  
                  // Contact Information
                  _buildContactInfoSection(),
                  
                  const SizedBox(height: PremiumTheme.spacingXL),
                  
                  // Save Button
                  PremiumButton(
                    text: 'Save Changes',
                    onPressed: _isLoading ? null : _saveProfile,
                    isLoading: _isLoading,
                    icon: Icons.save,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfilePictureSection() {
    return PremiumCard(
      child: Column(
        children: [
          Text(
            'Profile Picture',
            style: PremiumTheme.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: PremiumTheme.spacingL),
          
          // Profile Avatar
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: PremiumTheme.primaryGradient,
              borderRadius: BorderRadius.circular(60),
              boxShadow: PremiumTheme.elevatedShadow,
            ),
            child: const Icon(
              Icons.person,
              size: 60,
              color: PremiumTheme.white,
            ),
          ),
          
          const SizedBox(height: PremiumTheme.spacingM),
          
          PremiumButton(
            text: 'Change Photo',
            type: PremiumButtonType.outline,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Photo upload feature coming soon!'),
                  backgroundColor: PremiumTheme.primaryBlue,
                ),
              );
            },
            icon: Icons.camera_alt,
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoSection() {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Information',
            style: PremiumTheme.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: PremiumTheme.spacingL),
          
          // Name Field
          _buildTextField(
            controller: _nameController,
            label: 'Full Name',
            icon: Icons.person_outline,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your name';
              }
              return null;
            },
          ),
          
          const SizedBox(height: PremiumTheme.spacingM),
          
          // Campus ID Field
          _buildTextField(
            controller: _campusIdController,
            label: 'Campus ID',
            icon: Icons.badge_outlined,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your campus ID';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfoSection() {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contact Information',
            style: PremiumTheme.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: PremiumTheme.spacingL),
          
          // Email Field
          _buildTextField(
            controller: _emailController,
            label: 'Email Address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          
          const SizedBox(height: PremiumTheme.spacingM),
          
          // Phone Field
          _buildTextField(
            controller: _phoneController,
            label: 'Phone Number',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your phone number';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: PremiumTheme.primaryBlue),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          borderSide: BorderSide(color: PremiumTheme.mediumGrey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          borderSide: BorderSide(color: PremiumTheme.mediumGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          borderSide: BorderSide(color: PremiumTheme.primaryBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          borderSide: BorderSide(color: PremiumTheme.errorRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          borderSide: BorderSide(color: PremiumTheme.errorRed, width: 2),
        ),
        filled: true,
        fillColor: PremiumTheme.white,
      ),
    );
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUser = authProvider.currentUser;
      
      if (currentUser != null) {
        // Create updated user
        final updatedUser = User(
          id: currentUser.id,
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          campusId: _campusIdController.text.trim(),
          phone: _phoneController.text.trim(),
          userType: currentUser.userType,
          walletBalance: currentUser.walletBalance,
          profileImage: currentUser.profileImage,
        );

        // Update user in provider
        authProvider.updateUser(updatedUser);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully!'),
              backgroundColor: PremiumTheme.successGreen,
              behavior: SnackBarBehavior.floating,
            ),
          );
          
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating profile: $e'),
            backgroundColor: PremiumTheme.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
