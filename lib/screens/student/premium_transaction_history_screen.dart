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

class PremiumTransactionHistoryScreen extends StatefulWidget {
  const PremiumTransactionHistoryScreen({super.key});

  @override
  State<PremiumTransactionHistoryScreen> createState() => _PremiumTransactionHistoryScreenState();
}

class _PremiumTransactionHistoryScreenState extends State<PremiumTransactionHistoryScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final NumberFormat _currencyFormat = NumberFormat.currency(symbol: '₹');
  final _searchController = TextEditingController();
  
  String _selectedFilter = 'All';
  String _selectedTimeRange = 'All Time';
  String _searchQuery = '';
  
  final List<String> _filters = ['All', 'Income', 'Expense', 'Top-up', 'Refund'];
  final List<String> _timeRanges = ['All Time', 'Today', 'This Week', 'This Month', 'Last 3 Months'];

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
    _searchController.dispose();
    super.dispose();
  }

  List<Transaction> _getFilteredTransactions(List<Transaction> transactions) {
    var filtered = transactions;

    // Filter by type
    if (_selectedFilter != 'All') {
      filtered = filtered.where((transaction) {
        switch (_selectedFilter) {
          case 'Income':
            return transaction.amount > 0 && transaction.type != TransactionType.topUp;
          case 'Expense':
            return transaction.amount < 0;
          case 'Top-up':
            return transaction.type == TransactionType.topUp;
          case 'Refund':
            return transaction.description.toLowerCase().contains('refund');
          default:
            return true;
        }
      }).toList();
    }

    // Filter by time range
    final now = DateTime.now();
    switch (_selectedTimeRange) {
      case 'Today':
        filtered = filtered.where((t) => 
          t.timestamp.day == now.day && 
          t.timestamp.month == now.month && 
          t.timestamp.year == now.year
        ).toList();
        break;
      case 'This Week':
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        filtered = filtered.where((t) => t.timestamp.isAfter(weekStart)).toList();
        break;
      case 'This Month':
        filtered = filtered.where((t) => 
          t.timestamp.month == now.month && 
          t.timestamp.year == now.year
        ).toList();
        break;
      case 'Last 3 Months':
        final threeMonthsAgo = now.subtract(const Duration(days: 90));
        filtered = filtered.where((t) => t.timestamp.isAfter(threeMonthsAgo)).toList();
        break;
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((t) => 
        t.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        (t.orderId?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)
      ).toList();
    }

    // Sort by timestamp (newest first)
    filtered.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return filtered;
  }

  Map<String, List<Transaction>> _groupTransactionsByDate(List<Transaction> transactions) {
    final Map<String, List<Transaction>> grouped = {};
    
    for (final transaction in transactions) {
      final dateKey = DateFormat('MMM dd, yyyy').format(transaction.timestamp);
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(transaction);
    }
    
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumTheme.lightGrey,
      body: Consumer2<AuthProvider, OrderProvider>(
        builder: (context, authProvider, orderProvider, child) {
          if (authProvider.currentUser == null) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          final user = authProvider.currentUser!;
          final allTransactions = orderProvider.getTransactionsByUser(user.id);
          final filteredTransactions = _getFilteredTransactions(allTransactions);
          final groupedTransactions = _groupTransactionsByDate(filteredTransactions);
          
          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: CustomScrollView(
                slivers: [
                  // Premium App Bar
                  _buildSliverAppBar(),
                  
                  // Filters and Search
                  _buildFiltersAndSearch(),
                  
                  // Transaction Statistics
                  _buildTransactionStatistics(filteredTransactions),
                  
                  // Transactions List
                  _buildTransactionsList(groupedTransactions),
                ],
              ),
            ),
          );
        },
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
        'Transaction History',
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
                    Icons.history,
                    color: PremiumTheme.white,
                    size: 24,
                  ),
                  const SizedBox(width: PremiumTheme.spacingS),
                  Text(
                    'View all your transactions',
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

  Widget _buildFiltersAndSearch() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(PremiumTheme.spacingL),
        child: Column(
          children: [
            // Search Bar
            PremiumCard(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search transactions...',
                  prefixIcon: const Icon(Icons.search, color: PremiumTheme.mediumGrey),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: PremiumTheme.mediumGrey),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: PremiumTheme.lightGrey,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),
            
            const SizedBox(height: PremiumTheme.spacingM),
            
            // Filter Chips
            Row(
              children: [
                Expanded(
                  child: SizedBox(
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
                ),
              ],
            ),
            
            const SizedBox(height: PremiumTheme.spacingS),
            
            // Time Range Filter
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _timeRanges.length,
                      itemBuilder: (context, index) {
                        final timeRange = _timeRanges[index];
                        final isSelected = _selectedTimeRange == timeRange;
                        
                        return Padding(
                          padding: EdgeInsets.only(
                            right: index < _timeRanges.length - 1 ? PremiumTheme.spacingS : 0,
                          ),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedTimeRange = timeRange;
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
                                    ? PremiumTheme.successGreen
                                    : PremiumTheme.white,
                                borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                                border: Border.all(
                                  color: isSelected 
                                      ? PremiumTheme.successGreen
                                      : PremiumTheme.lightGrey,
                                ),
                              ),
                              child: Text(
                                timeRange,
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
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionStatistics(List<Transaction> transactions) {
    final totalIncome = transactions
        .where((t) => t.amount > 0)
        .fold(0.0, (sum, t) => sum + t.amount);
    final totalExpense = transactions
        .where((t) => t.amount < 0)
        .fold(0.0, (sum, t) => sum + t.amount.abs());
    
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
        child: Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Income',
                _currencyFormat.format(totalIncome),
                Icons.trending_up,
                PremiumTheme.successGreen,
              ),
            ),
            const SizedBox(width: PremiumTheme.spacingM),
            Expanded(
              child: _buildStatCard(
                'Total Expense',
                _currencyFormat.format(totalExpense),
                Icons.trending_down,
                PremiumTheme.errorRed,
              ),
            ),
            const SizedBox(width: PremiumTheme.spacingM),
            Expanded(
              child: _buildStatCard(
                'Transactions',
                '${transactions.length}',
                Icons.receipt_long,
                PremiumTheme.primaryBlue,
              ),
            ),
          ],
        ),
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

  Widget _buildTransactionsList(Map<String, List<Transaction>> groupedTransactions) {
    if (groupedTransactions.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 64,
                color: PremiumTheme.mediumGrey,
              ),
              const SizedBox(height: PremiumTheme.spacingM),
              Text(
                'No transactions found',
                style: PremiumTheme.titleMedium.copyWith(
                  color: PremiumTheme.mediumGrey,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: PremiumTheme.spacingS),
              Text(
                'Try adjusting your filters or search terms',
                style: PremiumTheme.bodyMedium.copyWith(
                  color: PremiumTheme.mediumGrey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final dateKeys = groupedTransactions.keys.toList();
          final dateKey = dateKeys[index];
          final transactions = groupedTransactions[dateKey]!;
          
          return AnimationLimiter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PremiumTheme.spacingL,
                    vertical: PremiumTheme.spacingM,
                  ),
                  child: Text(
                    dateKey,
                    style: PremiumTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: PremiumTheme.primaryBlue,
                    ),
                  ),
                ),
                
                // Transactions for this date
                ...transactions.asMap().entries.map((entry) {
                  final transactionIndex = entry.key;
                  final transaction = entry.value;
                  
                  return AnimationConfiguration.staggeredList(
                    position: transactionIndex,
                    duration: PremiumTheme.mediumAnimation,
                    child: SlideAnimation(
                      verticalOffset: 50.0,
                      child: FadeInAnimation(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: PremiumTheme.spacingL,
                          ),
                          child: _buildTransactionCard(transaction),
                        ),
                      ),
                    ),
                  );
                }).toList(),
                
                const SizedBox(height: PremiumTheme.spacingL),
              ],
            ),
          );
        },
        childCount: groupedTransactions.length,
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
            _getTransactionIcon(transaction),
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
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('h:mm a').format(transaction.timestamp),
              style: PremiumTheme.bodySmall.copyWith(
                color: PremiumTheme.mediumGrey,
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
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: _getTransactionTypeColor(transaction.type).withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _getTransactionTypeLabel(transaction.type),
                style: PremiumTheme.labelSmall.copyWith(
                  color: _getTransactionTypeColor(transaction.type),
                  fontWeight: FontWeight.w600,
                ),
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

  IconData _getTransactionIcon(Transaction transaction) {
    switch (transaction.type) {
      case TransactionType.topUp:
        return Icons.add_circle;
      case TransactionType.payment:
        return Icons.payment;
      case TransactionType.refund:
        return Icons.refresh;
      case TransactionType.bonus:
        return Icons.card_giftcard;
    }
  }

  Color _getTransactionTypeColor(TransactionType type) {
    switch (type) {
      case TransactionType.topUp:
        return PremiumTheme.primaryBlue;
      case TransactionType.payment:
        return PremiumTheme.errorRed;
      case TransactionType.refund:
        return PremiumTheme.successGreen;
      case TransactionType.bonus:
        return PremiumTheme.warningOrange;
    }
  }

  String _getTransactionTypeLabel(TransactionType type) {
    switch (type) {
      case TransactionType.topUp:
        return 'Top-up';
      case TransactionType.payment:
        return 'Payment';
      case TransactionType.refund:
        return 'Refund';
      case TransactionType.bonus:
        return 'Bonus';
    }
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
            _buildDetailRow('Type', _getTransactionTypeLabel(transaction.type)),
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
}
