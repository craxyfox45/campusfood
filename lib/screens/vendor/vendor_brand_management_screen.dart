import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../constants/app_constants.dart';
import '../../models/vendor.dart';

class VendorBrandManagementScreen extends StatefulWidget {
  const VendorBrandManagementScreen({super.key});

  @override
  State<VendorBrandManagementScreen> createState() => _VendorBrandManagementScreenState();
}

class _VendorBrandManagementScreenState extends State<VendorBrandManagementScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  final _formKey = GlobalKey<FormState>();
  final _taglineController = TextEditingController();
  
  String _selectedPrimaryColor = '#1E3A8A';
  String _selectedSecondaryColor = '#3B82F6';
  String _selectedAccentColor = '#60A5FA';
  String _selectedFontFamily = 'Poppins';
  
  final List<String> _colorOptions = [
    '#1E3A8A', '#3B82F6', '#10B981', '#F59E0B', '#EF4444', '#8B5CF6',
    '#14B8A6', '#F97316', '#EC4899', '#6366F1', '#84CC16', '#F43F5E'
  ];
  
  final List<String> _fontOptions = [
    'Poppins', 'Inter', 'Roboto', 'Open Sans', 'Lato', 'Montserrat'
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppConstants.mediumAnimation,
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _taglineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text('Brand Management'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saveBranding,
            child: const Text(
              'Save',
              style: TextStyle(
                color: AppTheme.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Brand Preview Card
                _buildBrandPreviewCard(),
                
                const SizedBox(height: 24),
                
                // Brand Settings
                _buildBrandSettingsCard(),
                
                const SizedBox(height: 24),
                
                // Color Palette
                _buildColorPaletteCard(),
                
                const SizedBox(height: 24),
                
                // Typography
                _buildTypographyCard(),
                
                const SizedBox(height: 24),
                
                // Brand Assets
                _buildBrandAssetsCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandPreviewCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Brand Preview',
              style: AppTheme.headingSmall,
            ),
            const SizedBox(height: 16),
            
            // Preview Container
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(int.parse(_selectedPrimaryColor.replaceFirst('#', '0xFF'))),
                    Color(int.parse(_selectedSecondaryColor.replaceFirst('#', '0xFF'))),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  // Logo Placeholder
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppTheme.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.restaurant,
                      color: AppTheme.white,
                      size: 30,
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Vendor Name
                  Text(
                    'Your Canteen Name',
                    style: AppTheme.headingSmall.copyWith(
                      color: AppTheme.white,
                      fontFamily: _selectedFontFamily,
                    ),
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Tagline
                  Text(
                    _taglineController.text.isEmpty 
                        ? 'Your brand tagline here'
                        : _taglineController.text,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.white.withOpacity(0.9),
                      fontFamily: _selectedFontFamily,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandSettingsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Brand Settings',
              style: AppTheme.headingSmall,
            ),
            const SizedBox(height: 16),
            
            // Tagline Input
            TextFormField(
              controller: _taglineController,
              decoration: const InputDecoration(
                labelText: 'Brand Tagline',
                hintText: 'Enter your canteen tagline',
                prefixIcon: Icon(Icons.tag),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorPaletteCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Color Palette',
              style: AppTheme.headingSmall,
            ),
            const SizedBox(height: 16),
            
            // Primary Color
            _buildColorSelector(
              'Primary Color',
              _selectedPrimaryColor,
              (color) => setState(() => _selectedPrimaryColor = color),
            ),
            
            const SizedBox(height: 16),
            
            // Secondary Color
            _buildColorSelector(
              'Secondary Color',
              _selectedSecondaryColor,
              (color) => setState(() => _selectedSecondaryColor = color),
            ),
            
            const SizedBox(height: 16),
            
            // Accent Color
            _buildColorSelector(
              'Accent Color',
              _selectedAccentColor,
              (color) => setState(() => _selectedAccentColor = color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorSelector(String title, String selectedColor, Function(String) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _colorOptions.map((color) {
            final isSelected = color == selectedColor;
            return GestureDetector(
              onTap: () => onChanged(color),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Color(int.parse(color.replaceFirst('#', '0xFF'))),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check,
                        color: AppTheme.white,
                        size: 20,
                      )
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTypographyCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Typography',
              style: AppTheme.headingSmall,
            ),
            const SizedBox(height: 16),
            
            Text(
              'Font Family',
              style: AppTheme.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            
            DropdownButtonFormField<String>(
              value: _selectedFontFamily,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.font_download),
              ),
              items: _fontOptions.map((font) {
                return DropdownMenuItem(
                  value: font,
                  child: Text(
                    font,
                    style: TextStyle(fontFamily: font),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedFontFamily = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandAssetsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Brand Assets',
              style: AppTheme.headingSmall,
            ),
            const SizedBox(height: 16),
            
            // Logo Upload
            _buildAssetUpload(
              'Logo',
              'Upload your canteen logo',
              Icons.image,
            ),
            
            const SizedBox(height: 16),
            
            // Banner Upload
            _buildAssetUpload(
              'Banner',
              'Upload promotional banner',
              Icons.photo_library,
            ),
            
            const SizedBox(height: 16),
            
            // Menu Images
            _buildAssetUpload(
              'Menu Images',
              'Upload food item photos',
              Icons.restaurant_menu,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetUpload(String title, String description, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.lightGrey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.mediumGrey.withOpacity(0.3),
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 32,
            color: AppTheme.mediumGrey,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppTheme.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.mediumGrey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              // Handle file upload
            },
            icon: const Icon(Icons.upload),
            label: const Text('Upload'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: AppTheme.white,
            ),
          ),
        ],
      ),
    );
  }

  void _saveBranding() {
    if (_formKey.currentState!.validate()) {
      // Save branding settings
      final branding = VendorBranding(
        primaryColor: _selectedPrimaryColor,
        secondaryColor: _selectedSecondaryColor,
        accentColor: _selectedAccentColor,
        fontFamily: _selectedFontFamily,
        tagline: _taglineController.text,
      );
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Brand settings saved successfully!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }
}
