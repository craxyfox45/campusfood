import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../widgets/premium/premium_button.dart';
import '../../models/transaction.dart';

class PremiumTopUpScreen extends StatefulWidget {
  const PremiumTopUpScreen({super.key});

  @override
  State<PremiumTopUpScreen> createState() => _PremiumTopUpScreenState();
}

class _PremiumTopUpScreenState extends State<PremiumTopUpScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final NumberFormat _currencyFormat = NumberFormat.currency(symbol: '₹');
  final _customAmountController = TextEditingController();
  
  final List<double> _quickAmounts = [100, 250, 500, 1000, 2000, 5000];
  double? _selectedAmount;
  String _selectedPaymentMethod = 'upi';
  bool _isProcessing = false;
  
  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'id': 'upi',
      'name': 'UPI Payment',
      'icon': Icons.payment,
      'description': 'Pay using UPI (Google Pay, PhonePe, etc.)',
      'isAvailable': true,
    },
    {
      'id': 'card',
      'name': 'Credit/Debit Card',
      'icon': Icons.credit_card,
      'description': 'Pay using your credit or debit card',
      'isAvailable': true,
    },
    {
      'id': 'netbanking',
      'name': 'Net Banking',
      'icon': Icons.account_balance,
      'description': 'Pay using your bank account',
      'isAvailable': true,
    },
  ];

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
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _customAmountController.dispose();
    super.dispose();
  }

  Future<void> _processTopUp() async {
    if (_selectedAmount == null || _selectedAmount! <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a valid amount'),
          backgroundColor: PremiumTheme.errorRed,
        ),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 3));

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    if (authProvider.currentUser == null) {
      setState(() {
        _isProcessing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User not found. Please login again.'),
            backgroundColor: PremiumTheme.errorRed,
          ),
        );
      }
      return;
    }

    // Update wallet balance
    final currentBalance = authProvider.currentUser!.walletBalance;
    final newBalance = currentBalance + _selectedAmount!;
    authProvider.updateWalletBalance(newBalance);

    // Create transaction record
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: authProvider.currentUser!.id,
      type: TransactionType.topUp,
      amount: _selectedAmount!,
      description: 'Wallet top-up via ${_getPaymentMethodName(_selectedPaymentMethod)}',
      timestamp: DateTime.now(),
    );

    // Add transaction to order provider
    orderProvider.addTransaction(transaction);

    setState(() {
      _isProcessing = false;
    });

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully added ${_currencyFormat.format(_selectedAmount!)} to your wallet!'),
          backgroundColor: PremiumTheme.successGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          ),
        ),
      );
    }
  }

  String _getPaymentMethodName(String methodId) {
    final method = _paymentMethods.firstWhere((m) => m['id'] == methodId);
    return method['name'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumTheme.lightGrey,
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          if (authProvider.currentUser == null) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          final user = authProvider.currentUser!;
          
          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: CustomScrollView(
                slivers: [
                  // Premium App Bar
                  _buildSliverAppBar(),
                  
                  // Top-up Content
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        // Current Balance Card
                        _buildCurrentBalanceCard(user),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Amount Selection
                        _buildAmountSelection(),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Payment Methods
                        _buildPaymentMethods(),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Top-up Summary
                        _buildTopUpSummary(),
                        
                        const SizedBox(height: PremiumTheme.spacingXL),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      // Sticky Bottom Bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(PremiumTheme.spacingL),
        decoration: BoxDecoration(
          color: PremiumTheme.white,
          boxShadow: [
            BoxShadow(
              color: PremiumTheme.mediumGrey.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Total Amount
              if (_selectedAmount != null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Amount to Add',
                      style: PremiumTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _currencyFormat.format(_selectedAmount!),
                      style: PremiumTheme.titleLarge.copyWith(
                        color: PremiumTheme.primaryBlue,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: PremiumTheme.spacingM),
              ],
              
              // Top-up Button
              PremiumButton(
                text: _isProcessing ? 'Processing...' : 'Add Money',
                type: PremiumButtonType.gradient,
                onPressed: _isProcessing ? null : _processTopUp,
                isFullWidth: true,
                icon: _isProcessing ? null : Icons.add,
                isLoading: _isProcessing,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: PremiumTheme.primaryBlue,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: PremiumTheme.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'Top Up Wallet',
        style: PremiumTheme.titleLarge.copyWith(
          color: PremiumTheme.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                PremiumTheme.primaryBlue,
                PremiumTheme.primaryBlue.withOpacity(0.8),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(
                left: PremiumTheme.spacingL,
                right: PremiumTheme.spacingL,
                top: 60,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet,
                    color: PremiumTheme.white,
                    size: 24,
                  ),
                  const SizedBox(width: PremiumTheme.spacingS),
                  Text(
                    'Add money to your wallet',
                    style: PremiumTheme.titleMedium.copyWith(
                      color: PremiumTheme.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentBalanceCard(user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                PremiumTheme.successGreen,
                PremiumTheme.successGreen.withOpacity(0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(PremiumTheme.radiusLarge),
          ),
          padding: const EdgeInsets.all(PremiumTheme.spacingXL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current Balance',
                style: PremiumTheme.titleLarge.copyWith(
                  color: PremiumTheme.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              
              const SizedBox(height: PremiumTheme.spacingM),
              
              Text(
                _currencyFormat.format(user.walletBalance ?? 0.0),
                style: PremiumTheme.headlineLarge.copyWith(
                  color: PremiumTheme.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 36,
                ),
              ),
              
              const SizedBox(height: PremiumTheme.spacingS),
              
              Text(
                'Available for payments and purchases',
                style: PremiumTheme.bodyMedium.copyWith(
                  color: PremiumTheme.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountSelection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Amount',
              style: PremiumTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            
            // Quick Amount Buttons
            Text(
              'Quick Amounts',
              style: PremiumTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingS),
            
            Wrap(
              spacing: PremiumTheme.spacingS,
              runSpacing: PremiumTheme.spacingS,
              children: _quickAmounts.map((amount) {
                final isSelected = _selectedAmount == amount;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedAmount = amount;
                      _customAmountController.clear();
                    });
                  },
                  child: AnimatedContainer(
                    duration: PremiumTheme.fastAnimation,
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(
                      horizontal: PremiumTheme.spacingM,
                      vertical: PremiumTheme.spacingS,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? PremiumTheme.primaryBlue
                          : PremiumTheme.lightGrey,
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                      border: Border.all(
                        color: isSelected 
                            ? PremiumTheme.primaryBlue
                            : PremiumTheme.mediumGrey,
                      ),
                    ),
                    child: Text(
                      _currencyFormat.format(amount),
                      style: PremiumTheme.bodyMedium.copyWith(
                        color: isSelected 
                            ? PremiumTheme.white
                            : PremiumTheme.darkGrey,
                        fontWeight: isSelected 
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            
            const SizedBox(height: PremiumTheme.spacingL),
            
            // Custom Amount
            Text(
              'Custom Amount',
              style: PremiumTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingS),
            
            TextField(
              controller: _customAmountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter amount',
                prefixText: '₹ ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                ),
                contentPadding: const EdgeInsets.all(PremiumTheme.spacingM),
              ),
              onChanged: (value) {
                if (value.isNotEmpty) {
                  setState(() {
                    _selectedAmount = double.tryParse(value);
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethods() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Method',
              style: PremiumTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            
            ..._paymentMethods.map((method) => _buildPaymentMethodOption(method)),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodOption(Map<String, dynamic> method) {
    final isSelected = _selectedPaymentMethod == method['id'];
    final isAvailable = method['isAvailable'] as bool;
    
    return GestureDetector(
      onTap: isAvailable ? () {
        setState(() {
          _selectedPaymentMethod = method['id'];
        });
      } : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: PremiumTheme.spacingS),
        padding: const EdgeInsets.all(PremiumTheme.spacingM),
        decoration: BoxDecoration(
          color: isSelected 
              ? PremiumTheme.primaryBlue.withOpacity(0.1)
              : PremiumTheme.white,
          borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          border: Border.all(
            color: isSelected 
                ? PremiumTheme.primaryBlue
                : PremiumTheme.lightGrey,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              method['icon'],
              color: isSelected ? PremiumTheme.primaryBlue : PremiumTheme.mediumGrey,
              size: 24,
            ),
            const SizedBox(width: PremiumTheme.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method['name'],
                    style: PremiumTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? PremiumTheme.primaryBlue : PremiumTheme.darkGrey,
                    ),
                  ),
                  Text(
                    method['description'],
                    style: PremiumTheme.bodySmall.copyWith(
                      color: PremiumTheme.mediumGrey,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: PremiumTheme.primaryBlue,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopUpSummary() {
    if (_selectedAmount == null) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top-up Summary',
              style: PremiumTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            
            _buildSummaryRow('Amount to Add', _currencyFormat.format(_selectedAmount!)),
            _buildSummaryRow('Payment Method', _getPaymentMethodName(_selectedPaymentMethod)),
            _buildSummaryRow('Processing Fee', '₹0.00'),
            
            const SizedBox(height: PremiumTheme.spacingM),
            const Divider(),
            const SizedBox(height: PremiumTheme.spacingM),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: PremiumTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _currencyFormat.format(_selectedAmount!),
                  style: PremiumTheme.titleMedium.copyWith(
                    color: PremiumTheme.primaryBlue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PremiumTheme.spacingS),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: PremiumTheme.bodyMedium.copyWith(
              color: PremiumTheme.mediumGrey,
            ),
          ),
          Text(
            value,
            style: PremiumTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
