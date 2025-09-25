import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../widgets/premium/premium_button.dart';
import '../../models/transaction.dart';
import 'premium_transaction_history_screen.dart';
import 'premium_topup_screen.dart';

class PremiumWalletScreen extends StatefulWidget {
  const PremiumWalletScreen({super.key});

  @override
  State<PremiumWalletScreen> createState() => _PremiumWalletScreenState();
}

class _PremiumWalletScreenState extends State<PremiumWalletScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  final NumberFormat _currencyFormat = NumberFormat.currency(symbol: '₹');
  String _selectedFilter = 'All';
  
  final List<String> _filters = ['All', 'Income', 'Expense', 'Refund'];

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
    
    // Initialize order provider with mock data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      if (orderProvider.transactions.isEmpty) {
        orderProvider.initialize();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumTheme.lightGrey,
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          if (authProvider.currentUser == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 64,
                    color: PremiumTheme.mediumGrey,
                  ),
                  const SizedBox(height: PremiumTheme.spacingL),
                  Text(
                    'Please Login First',
                    style: PremiumTheme.titleLarge.copyWith(
                      color: PremiumTheme.mediumGrey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: PremiumTheme.spacingS),
                  Text(
                    'You need to be logged in to access your wallet',
                    style: PremiumTheme.bodyMedium.copyWith(
                      color: PremiumTheme.mediumGrey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: PremiumTheme.spacingL),
                  PremiumButton(
                    text: 'Refresh',
                    type: PremiumButtonType.primary,
                    onPressed: () {
                      // Refresh the screen
                      setState(() {});
                    },
                    icon: Icons.refresh,
                  ),
                ],
              ),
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
                  _buildSliverAppBar(user),
                  
                  // Wallet Content
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        // Wallet Balance Card
                        _buildWalletBalanceCard(user),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Quick Actions
                        _buildQuickActions(),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Statistics Cards
                        _buildStatisticsCards(user),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Transaction Filters
                        _buildTransactionFilters(),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Recent Transactions
                        _buildRecentTransactions(user),
                        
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
    );
  }

  Widget _buildSliverAppBar(user) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: PremiumTheme.primaryBlue,
      elevation: 0,
      title: Text(
        'Campus Wallet',
        style: PremiumTheme.titleLarge.copyWith(
          color: PremiumTheme.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: PremiumTheme.white),
          onPressed: () {
            final orderProvider = Provider.of<OrderProvider>(context, listen: false);
            orderProvider.initialize();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Transactions refreshed!'),
                backgroundColor: PremiumTheme.successGreen,
                behavior: SnackBarBehavior.floating,
                duration: Duration(seconds: 2),
              ),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.history, color: PremiumTheme.white),
          onPressed: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const PremiumTransactionHistoryScreen(),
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
          },
        ),
        IconButton(
          icon: const Icon(Icons.settings, color: PremiumTheme.white),
          onPressed: () {
            _showWalletSettings();
          },
        ),
      ],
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
                    'Manage your campus wallet',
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

  Widget _buildWalletBalanceCard(user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                PremiumTheme.primaryBlue,
                PremiumTheme.primaryBlue.withOpacity(0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(PremiumTheme.radiusLarge),
          ),
          padding: const EdgeInsets.all(PremiumTheme.spacingXL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Wallet Balance',
                    style: PremiumTheme.titleLarge.copyWith(
                      color: PremiumTheme.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PremiumTheme.spacingM,
                      vertical: PremiumTheme.spacingS,
                    ),
                    decoration: BoxDecoration(
                      color: PremiumTheme.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: PremiumTheme.successGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Active',
                          style: PremiumTheme.bodySmall.copyWith(
                            color: PremiumTheme.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: PremiumTheme.spacingL),
              
              Text(
                _currencyFormat.format(user.walletBalance ?? 0.0),
                style: PremiumTheme.headlineLarge.copyWith(
                  color: PremiumTheme.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 42,
                ),
              ),
              
              const SizedBox(height: PremiumTheme.spacingM),
              
              Text(
                'Available for payments and purchases',
                style: PremiumTheme.bodyMedium.copyWith(
                  color: PremiumTheme.white.withOpacity(0.8),
                ),
              ),
              
              const SizedBox(height: PremiumTheme.spacingXL),
              
              Row(
                children: [
                  Expanded(
                    child:                     PremiumButton(
                      text: 'Top Up',
                      type: PremiumButtonType.outline,
                      onPressed: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) =>
                                const PremiumTopUpScreen(),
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
                      },
                      icon: Icons.add,
                    ),
                  ),
                  
                  const SizedBox(width: PremiumTheme.spacingM),
                  
                  Expanded(
                    child:                     PremiumButton(
                      text: 'History',
                      type: PremiumButtonType.outline,
                      onPressed: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) =>
                                const PremiumTransactionHistoryScreen(),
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
                      },
                      icon: Icons.history,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: PremiumTheme.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: PremiumTheme.spacingM),
          
          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  'Send Money',
                  Icons.send,
                  PremiumTheme.successGreen,
                  () => _showSendMoneyDialog(),
                ),
              ),
              const SizedBox(width: PremiumTheme.spacingM),
              Expanded(
                child: _buildQuickActionCard(
                  'Request Money',
                  Icons.request_quote,
                  PremiumTheme.warningOrange,
                  () => _showRequestMoneyDialog(),
                ),
              ),
              const SizedBox(width: PremiumTheme.spacingM),
              Expanded(
                child: _buildQuickActionCard(
                  'Split Bill',
                  Icons.group,
                  PremiumTheme.primaryBlue,
                  () => _showSplitBillDialog(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: PremiumCard(
        child: Container(
          padding: const EdgeInsets.all(PremiumTheme.spacingM),
          child: Column(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: PremiumTheme.spacingS),
              Text(
                title,
                style: PremiumTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticsCards(user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This Month',
            style: PremiumTheme.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: PremiumTheme.spacingM),
          
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Spent',
                  '₹${((user.walletBalance ?? 0.0) * 0.3).toStringAsFixed(2)}',
                  Icons.trending_down,
                  PremiumTheme.errorRed,
                ),
              ),
              const SizedBox(width: PremiumTheme.spacingM),
              Expanded(
                child: _buildStatCard(
                  'Received',
                  '₹${((user.walletBalance ?? 0.0) * 0.1).toStringAsFixed(2)}',
                  Icons.trending_up,
                  PremiumTheme.successGreen,
                ),
              ),
              const SizedBox(width: PremiumTheme.spacingM),
              Expanded(
                child: _buildStatCard(
                  'Orders',
                  '12',
                  Icons.receipt_long,
                  PremiumTheme.warningOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return PremiumCard(
      child: Container(
        padding: const EdgeInsets.all(PremiumTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    Icons.trending_up,
                    color: color,
                    size: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: PremiumTheme.spacingS),
            Text(
              value,
              style: PremiumTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: PremiumTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: PremiumTheme.bodySmall.copyWith(
                color: PremiumTheme.mediumGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Transactions',
                style: PremiumTheme.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          const PremiumTransactionHistoryScreen(),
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
                },
                child: Text(
                  'View All',
                  style: PremiumTheme.bodyMedium.copyWith(
                    color: PremiumTheme.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: PremiumTheme.spacingM),
          
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;
                
                return Padding(
                  padding: EdgeInsets.only(
                    right: index < _filters.length - 1 ? PremiumTheme.spacingS : 0,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedFilter = filter;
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
                            : PremiumTheme.white,
                        borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                        border: Border.all(
                          color: isSelected 
                              ? PremiumTheme.primaryBlue
                              : PremiumTheme.lightGrey,
                        ),
                      ),
                      child: Text(
                        filter,
                        style: PremiumTheme.bodyMedium.copyWith(
                          color: isSelected 
                              ? PremiumTheme.white
                              : PremiumTheme.mediumGrey,
                          fontWeight: isSelected 
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions(user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          var transactions = orderProvider.getTransactionsByUser(user.id);
          
          // Sort transactions by timestamp (newest first)
          transactions.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          
          // Filter transactions based on selected filter
          if (_selectedFilter != 'All') {
            transactions = transactions.where((transaction) {
              switch (_selectedFilter) {
                case 'Income':
                  return transaction.amount > 0;
                case 'Expense':
                  return transaction.amount < 0;
                case 'Refund':
                  return transaction.description.toLowerCase().contains('refund');
                default:
                  return true;
              }
            }).toList();
          }
          
          if (transactions.isEmpty) {
            return PremiumCard(
              child: Container(
                padding: const EdgeInsets.all(PremiumTheme.spacingXL),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 64,
                      color: PremiumTheme.mediumGrey,
                    ),
                    const SizedBox(height: PremiumTheme.spacingM),
                    Text(
                      'No transactions yet',
                      style: PremiumTheme.titleMedium.copyWith(
                        color: PremiumTheme.mediumGrey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: PremiumTheme.spacingS),
                    Text(
                      'Your transaction history will appear here',
                      style: PremiumTheme.bodyMedium.copyWith(
                        color: PremiumTheme.mediumGrey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: PremiumTheme.spacingL),
                    PremiumButton(
                      text: 'Create Sample Transaction',
                      type: PremiumButtonType.outline,
                      onPressed: () {
                        _createSampleTransaction(user.id);
                      },
                      icon: Icons.add,
                    ),
                  ],
                ),
              ),
            );
          }
          
          final recentTransactions = transactions.take(5).toList();
          
          return AnimationLimiter(
            child: Column(
              children: List.generate(
                recentTransactions.length,
                (index) {
                  final transaction = recentTransactions[index];
                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: PremiumTheme.mediumAnimation,
                    child: SlideAnimation(
                      verticalOffset: 50.0,
                      child: FadeInAnimation(
                        child: _buildTransactionCard(transaction),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTransactionCard(Transaction transaction) {
    final isIncome = transaction.amount > 0;
    final isExpense = transaction.amount < 0;
    
    return PremiumCard(
      margin: const EdgeInsets.only(bottom: PremiumTheme.spacingS),
      child: ListTile(
        contentPadding: const EdgeInsets.all(PremiumTheme.spacingM),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: isIncome 
                ? PremiumTheme.successGreen.withOpacity(0.1)
                : isExpense 
                    ? PremiumTheme.errorRed.withOpacity(0.1)
                    : PremiumTheme.primaryBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          ),
          child: Icon(
            isIncome 
                ? Icons.arrow_downward
                : isExpense 
                    ? Icons.arrow_upward
                    : Icons.swap_horiz,
            color: isIncome 
                ? PremiumTheme.successGreen
                : isExpense 
                    ? PremiumTheme.errorRed
                    : PremiumTheme.primaryBlue,
            size: 24,
          ),
        ),
        title: Text(
          transaction.description,
          style: PremiumTheme.titleSmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          DateFormat('MMM dd, yyyy • h:mm a').format(transaction.timestamp),
          style: PremiumTheme.bodySmall.copyWith(
            color: PremiumTheme.mediumGrey,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${isIncome ? '+' : ''}${_currencyFormat.format(transaction.amount.abs())}',
              style: PremiumTheme.titleSmall.copyWith(
                color: isIncome 
                    ? PremiumTheme.successGreen
                    : isExpense 
                        ? PremiumTheme.errorRed
                        : PremiumTheme.primaryBlue,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (transaction.orderId != null)
              Text(
                'Order #${transaction.orderId!.substring(transaction.orderId!.length - 6)}',
                style: PremiumTheme.labelSmall.copyWith(
                  color: PremiumTheme.mediumGrey,
                ),
              ),
          ],
        ),
        onTap: () {
          _showTransactionDetails(transaction);
        },
      ),
    );
  }

  void _showWalletSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusLarge),
        ),
        title: Text(
          'Wallet Settings',
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.security, color: PremiumTheme.primaryBlue),
              title: const Text('Security Settings'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.pop(context);
                _showSecuritySettings();
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications, color: PremiumTheme.primaryBlue),
              title: const Text('Notification Settings'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.pop(context);
                _showNotificationSettings();
              },
            ),
            ListTile(
              leading: const Icon(Icons.help, color: PremiumTheme.primaryBlue),
              title: const Text('Help & Support'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.pop(context);
                _showHelpSupport();
              },
            ),
          ],
        ),
        actions: [
          PremiumButton(
            text: 'Close',
            type: PremiumButtonType.outline,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showSendMoneyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusLarge),
        ),
        title: Text(
          'Send Money',
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text('Send money feature coming soon!'),
        actions: [
          PremiumButton(
            text: 'OK',
            type: PremiumButtonType.primary,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showRequestMoneyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusLarge),
        ),
        title: Text(
          'Request Money',
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text('Request money feature coming soon!'),
        actions: [
          PremiumButton(
            text: 'OK',
            type: PremiumButtonType.primary,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showSplitBillDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusLarge),
        ),
        title: Text(
          'Split Bill',
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text('Split bill feature coming soon!'),
        actions: [
          PremiumButton(
            text: 'OK',
            type: PremiumButtonType.primary,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showTransactionDetails(Transaction transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusLarge),
        ),
        title: Text(
          'Transaction Details',
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Description', transaction.description),
            _buildDetailRow('Amount', _currencyFormat.format(transaction.amount)),
            _buildDetailRow('Date', DateFormat('MMM dd, yyyy').format(transaction.timestamp)),
            _buildDetailRow('Time', DateFormat('h:mm a').format(transaction.timestamp)),
            if (transaction.orderId != null)
              _buildDetailRow('Order ID', transaction.orderId!),
          ],
        ),
        actions: [
          PremiumButton(
            text: 'Close',
            type: PremiumButtonType.outline,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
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

  void _showSecuritySettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Security settings coming soon!'),
        backgroundColor: PremiumTheme.primaryBlue,
      ),
    );
  }

  void _showNotificationSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notification settings coming soon!'),
        backgroundColor: PremiumTheme.primaryBlue,
      ),
    );
  }

  void _showHelpSupport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Help & support coming soon!'),
        backgroundColor: PremiumTheme.primaryBlue,
      ),
    );
  }

  void _createSampleTransaction(String userId) {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    
    // Create a sample transaction
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      type: TransactionType.payment,
      amount: -12.50,
      description: 'Payment for Campus Cafe order',
      timestamp: DateTime.now(),
      orderId: 'sample_${DateTime.now().millisecondsSinceEpoch}',
    );
    
    orderProvider.addTransaction(transaction);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sample transaction created!'),
        backgroundColor: PremiumTheme.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    );
  }
}