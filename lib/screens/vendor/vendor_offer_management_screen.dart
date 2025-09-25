import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_theme.dart';
import '../../constants/app_constants.dart';
import '../../models/vendor.dart';

class VendorOfferManagementScreen extends StatefulWidget {
  const VendorOfferManagementScreen({super.key});

  @override
  State<VendorOfferManagementScreen> createState() => _VendorOfferManagementScreenState();
}

class _VendorOfferManagementScreenState extends State<VendorOfferManagementScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  final List<VendorOffer> _offers = [
    VendorOffer(
      id: '1',
      title: 'Tea Special',
      description: 'Get ₹1 off on every ₹10 tea order',
      type: OfferType.flatDiscount,
      value: 1.0,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
      applicableItems: ['tea', 'chai'],
      isActive: true,
      termsAndConditions: 'Valid only on wallet payments',
    ),
    VendorOffer(
      id: '2',
      title: 'Happy Hour',
      description: '20% off on all snacks from 3-5 PM',
      type: OfferType.percentageDiscount,
      value: 20.0,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 7)),
      applicableItems: ['samosa', 'kachori', 'pakora'],
      isActive: true,
      termsAndConditions: 'Valid only during 3-5 PM',
    ),
    VendorOffer(
      id: '3',
      title: 'Buy 1 Get 1',
      description: 'Buy any burger, get another free',
      type: OfferType.buyOneGetOne,
      value: 0.0,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 14)),
      applicableItems: ['burger', 'sandwich'],
      isActive: true,
      termsAndConditions: 'Lower value item free',
    ),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text('Offer Management'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateOfferDialog,
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            // Stats Cards
            Container(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Active Offers',
                      '${_offers.where((offer) => offer.isActive).length}',
                      Icons.local_offer,
                      AppTheme.successGreen,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Total Offers',
                      '${_offers.length}',
                      Icons.analytics,
                      AppTheme.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
            
            // Offers List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.defaultPadding,
                ),
                itemCount: _offers.length,
                itemBuilder: (context, index) {
                  final offer = _offers[index];
                  return _buildOfferCard(offer);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTheme.headingSmall.copyWith(
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.mediumGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfferCard(VendorOffer offer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.title,
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        offer.description,
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.mediumGrey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: offer.isActive 
                        ? AppTheme.successGreen.withOpacity(0.1)
                        : AppTheme.errorRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    offer.isActive ? 'Active' : 'Inactive',
                    style: AppTheme.bodySmall.copyWith(
                      color: offer.isActive 
                          ? AppTheme.successGreen
                          : AppTheme.errorRed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Offer Details
            Row(
              children: [
                Icon(
                  _getOfferIcon(offer.type),
                  size: 16,
                  color: AppTheme.primaryBlue,
                ),
                const SizedBox(width: 8),
                Text(
                  _getOfferTypeLabel(offer.type),
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 16),
                if (offer.value > 0) ...[
                  Text(
                    offer.type == OfferType.percentageDiscount
                        ? '${offer.value.toInt()}% OFF'
                        : '₹${offer.value.toInt()} OFF',
                    style: AppTheme.bodyLarge.copyWith(
                      color: AppTheme.successGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Validity
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 16,
                  color: AppTheme.mediumGrey,
                ),
                const SizedBox(width: 8),
                Text(
                  'Valid until ${DateFormat('MMM dd, yyyy').format(offer.endDate)}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.mediumGrey,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _editOffer(offer),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _toggleOfferStatus(offer),
                    icon: Icon(
                      offer.isActive ? Icons.pause : Icons.play_arrow,
                      size: 16,
                    ),
                    label: Text(offer.isActive ? 'Pause' : 'Activate'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: offer.isActive 
                          ? AppTheme.warningOrange
                          : AppTheme.successGreen,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getOfferIcon(OfferType type) {
    switch (type) {
      case OfferType.flatDiscount:
        return Icons.money_off;
      case OfferType.percentageDiscount:
        return Icons.percent;
      case OfferType.buyOneGetOne:
        return Icons.card_giftcard;
      case OfferType.comboOffer:
        return Icons.restaurant_menu;
      case OfferType.happyHour:
        return Icons.schedule;
      case OfferType.walletDiscount:
        return Icons.account_balance_wallet;
    }
  }

  String _getOfferTypeLabel(OfferType type) {
    switch (type) {
      case OfferType.flatDiscount:
        return 'Flat Discount';
      case OfferType.percentageDiscount:
        return 'Percentage Discount';
      case OfferType.buyOneGetOne:
        return 'Buy 1 Get 1';
      case OfferType.comboOffer:
        return 'Combo Offer';
      case OfferType.happyHour:
        return 'Happy Hour';
      case OfferType.walletDiscount:
        return 'Wallet Discount';
    }
  }

  void _showCreateOfferDialog() {
    showDialog(
      context: context,
      builder: (context) => _CreateOfferDialog(
        onOfferCreated: (offer) {
          setState(() {
            _offers.add(offer);
          });
        },
      ),
    );
  }

  void _editOffer(VendorOffer offer) {
    // Navigate to edit offer screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Edit offer functionality coming soon!'),
        backgroundColor: AppTheme.infoBlue,
      ),
    );
  }

  void _toggleOfferStatus(VendorOffer offer) {
    setState(() {
      final index = _offers.indexWhere((o) => o.id == offer.id);
      if (index != -1) {
        _offers[index] = VendorOffer(
          id: offer.id,
          title: offer.title,
          description: offer.description,
          type: offer.type,
          value: offer.value,
          startDate: offer.startDate,
          endDate: offer.endDate,
          applicableItems: offer.applicableItems,
          isActive: !offer.isActive,
          termsAndConditions: offer.termsAndConditions,
        );
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          offer.isActive 
              ? 'Offer paused successfully'
              : 'Offer activated successfully',
        ),
        backgroundColor: AppTheme.successGreen,
      ),
    );
  }
}

class _CreateOfferDialog extends StatefulWidget {
  final Function(VendorOffer) onOfferCreated;

  const _CreateOfferDialog({required this.onOfferCreated});

  @override
  State<_CreateOfferDialog> createState() => _CreateOfferDialogState();
}

class _CreateOfferDialogState extends State<_CreateOfferDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _valueController = TextEditingController();
  final _termsController = TextEditingController();
  
  OfferType _selectedType = OfferType.flatDiscount;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _valueController.dispose();
    _termsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create New Offer'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Offer Title',
                    hintText: 'e.g., Tea Special',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter offer title';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Description
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Describe your offer',
                  ),
                  maxLines: 2,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter description';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Offer Type
                DropdownButtonFormField<OfferType>(
                  value: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Offer Type',
                  ),
                  items: OfferType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(_getOfferTypeLabel(type)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedType = value!;
                    });
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Value
                TextFormField(
                  controller: _valueController,
                  decoration: InputDecoration(
                    labelText: _selectedType == OfferType.percentageDiscount
                        ? 'Discount Percentage'
                        : 'Discount Amount (₹)',
                    hintText: _selectedType == OfferType.percentageDiscount
                        ? 'e.g., 20'
                        : 'e.g., 10',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter discount value';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Date Range
                Row(
                  children: [
                    Expanded(
                      child: ListTile(
                        title: const Text('Start Date'),
                        subtitle: Text(DateFormat('MMM dd, yyyy').format(_startDate)),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _startDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date != null) {
                            setState(() {
                              _startDate = date;
                            });
                          }
                        },
                      ),
                    ),
                    Expanded(
                      child: ListTile(
                        title: const Text('End Date'),
                        subtitle: Text(DateFormat('MMM dd, yyyy').format(_endDate)),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _endDate,
                            firstDate: _startDate,
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date != null) {
                            setState(() {
                              _endDate = date;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Terms and Conditions
                TextFormField(
                  controller: _termsController,
                  decoration: const InputDecoration(
                    labelText: 'Terms & Conditions',
                    hintText: 'e.g., Valid only on wallet payments',
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _createOffer,
          child: const Text('Create Offer'),
        ),
      ],
    );
  }

  String _getOfferTypeLabel(OfferType type) {
    switch (type) {
      case OfferType.flatDiscount:
        return 'Flat Discount';
      case OfferType.percentageDiscount:
        return 'Percentage Discount';
      case OfferType.buyOneGetOne:
        return 'Buy 1 Get 1';
      case OfferType.comboOffer:
        return 'Combo Offer';
      case OfferType.happyHour:
        return 'Happy Hour';
      case OfferType.walletDiscount:
        return 'Wallet Discount';
    }
  }

  void _createOffer() {
    if (_formKey.currentState!.validate()) {
      final offer = VendorOffer(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        description: _descriptionController.text,
        type: _selectedType,
        value: double.tryParse(_valueController.text) ?? 0.0,
        startDate: _startDate,
        endDate: _endDate,
        termsAndConditions: _termsController.text,
      );
      
      widget.onOfferCreated(offer);
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Offer created successfully!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }
}
