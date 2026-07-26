import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/database/database_service.dart';
import '../../../../core/utils/pdf_generator.dart';
import '../widgets/transaction_list_item.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  String _searchQuery = '';
  DateTime? _selectedDate;
  String? _selectedCategory;
  bool? _isIncome;

  final List<String> _categories = [
    'Tümü',
    'Market',
    'Freelance',
    'Eğlence',
    'Kira',
    'Diğer',
    'Yemek',
    'Ulaşım',
    'Maaş',
    'Eğitim',
  ];

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dbService = DatabaseService();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'İşlemler',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded),
            tooltip: 'PDF Raporu Al',
            onPressed: () async {
              try {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('PDF Raporu hazırlanıyor...'),
                    duration: Duration(seconds: 1),
                  ),
                );
                await PdfGenerator.generateAndShareReport(dbService);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Hata oluştu: $e'),
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: dbService,
          builder: (context, child) {
            // Apply filtering dynamically on every build
            final filteredTransactions = dbService.transactions.where((tx) {
              final matchesSearch = tx.title.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  );
              final matchesCategory = _selectedCategory == null ||
                  _selectedCategory == 'Tümü' ||
                  tx.category == _selectedCategory;
              final matchesDate = _selectedDate == null ||
                  (tx.date.year == _selectedDate!.year &&
                      tx.date.month == _selectedDate!.month &&
                      tx.date.day == _selectedDate!.day);
              final matchesType = _isIncome == null || tx.isIncome == _isIncome;

              return matchesSearch && matchesCategory && matchesDate && matchesType;
            }).toList();

            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    border: Border(
                      bottom: BorderSide(
                        color: isDark ? Colors.white10 : Colors.grey.shade200,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Search Bar
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'İşlem ara...',
                            hintStyle: TextStyle(color: Colors.grey.shade500),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: Colors.grey.shade500,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Filters Row
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip(
                              label: _selectedDate == null
                                  ? 'Tarih'
                                  : DateFormat('dd MMM', 'tr_TR').format(_selectedDate!),
                              isSelected: _selectedDate != null,
                              icon: Icons.calendar_today_rounded,
                              onTap: () {
                                if (_selectedDate != null) {
                                  setState(() {
                                    _selectedDate = null;
                                  });
                                } else {
                                  _selectDate(context);
                                }
                              },
                              onLongPress: () => _selectDate(context),
                            ),
                            const SizedBox(width: 8),

                            PopupMenuButton<String>(
                              initialValue: _selectedCategory,
                              onSelected: (String item) {
                                setState(() {
                                  _selectedCategory = item;
                                });
                              },
                              itemBuilder: (BuildContext context) =>
                                  _categories.map((String category) {
                                    return PopupMenuItem<String>(
                                      value: category,
                                      child: Text(category),
                                    );
                                  }).toList(),
                              child: _buildFilterChip(
                                label: _selectedCategory ?? 'Kategori',
                                isSelected: _selectedCategory != null &&
                                    _selectedCategory != 'Tümü',
                                icon: Icons.category_rounded,
                                onTap: null, // Let popup handle it
                              ),
                            ),
                            const SizedBox(width: 8),

                            _buildFilterChip(
                              label: 'Gelir',
                              isSelected: _isIncome == true,
                              icon: Icons.arrow_upward_rounded,
                              color: Colors.green,
                              onTap: () {
                                setState(() {
                                  _isIncome = _isIncome == true ? null : true;
                                });
                              },
                            ),
                            const SizedBox(width: 8),

                            _buildFilterChip(
                              label: 'Gider',
                              isSelected: _isIncome == false,
                              icon: Icons.arrow_downward_rounded,
                              color: Colors.red,
                              onTap: () {
                                setState(() {
                                  _isIncome = _isIncome == false ? null : false;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // List of Transactions with Swipe-To-Delete (Dismissible)
                Expanded(
                  child: filteredTransactions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.receipt_long_rounded,
                                size: 64,
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'İşlem bulunamadı',
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: filteredTransactions.length,
                          itemBuilder: (context, index) {
                            final tx = filteredTransactions[index];
                            return Dismissible(
                              key: Key(tx.id.toString()),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade400,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(
                                  Icons.delete_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              confirmDismiss: (direction) async {
                                return await showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('İşlemi Sil'),
                                    content: Text('"${tx.title}" işlemini silmek istediğinize emin misiniz?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text('Vazgeç'),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.red,
                                        ),
                                        child: const Text('Sil'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              onDismissed: (direction) async {
                                final deletedTitle = tx.title;
                                await dbService.deleteTransaction(tx.id!);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('"$deletedTitle" silindi'),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              },
                              child: TransactionListItem(
                                transaction: tx,
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required IconData icon,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
    Color? color,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = color ?? theme.colorScheme.primary;

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.1)
              : (isDark ? Colors.grey.shade800 : Colors.grey.shade100),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? activeColor : Colors.grey.shade600,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? activeColor : Colors.grey.shade600,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
