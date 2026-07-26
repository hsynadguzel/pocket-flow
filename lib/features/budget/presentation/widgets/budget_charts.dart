import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/database/database_service.dart';
import '../../data/models/budget_model.dart';

class BudgetCharts extends StatelessWidget {
  const BudgetCharts({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220, // Constrain height
      child: Row(
        children: [
          Expanded(
            child: _buildChartContainer(
              context,
              title: 'Harcama Dağılımı',
              child: const BudgetPieChart(),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildChartContainer(
              context,
              title: 'Genel Durum',
              child: const BudgetRadialChart(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartContainer(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class BudgetPieChart extends StatelessWidget {
  const BudgetPieChart({super.key});

  @override
  Widget build(BuildContext context) {
    final dbService = DatabaseService();
    
    // Generate sections dynamically based on SQLite budgets
    final sortedBudgets = List<Budget>.from(dbService.budgets)
      ..sort((a, b) => b.spent.compareTo(a.spent));

    if (sortedBudgets.isEmpty) {
      return Center(
        child: Text(
          'Bütçe kaydı yok',
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
        ),
      );
    }

    // Simple color palette logic
    final colors = [
      Colors.blueAccent,
      Colors.purpleAccent,
      Colors.orangeAccent,
      Colors.greenAccent,
      Colors.redAccent,
      Colors.tealAccent,
    ];

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 25,
        sections: List.generate(sortedBudgets.length, (i) {
          final budget = sortedBudgets[i];
          final color = colors[i % colors.length];
          return PieChartSectionData(
            color: color,
            value: budget.spent > 0 ? budget.spent : 0.01, // Prevent 0 spent issues in pie
            title: '', // Too small for text inside
            radius: 18, // Don't make it too thick
            badgeWidget: _Badge(budget.icon, size: 20, borderColor: color),
            badgePositionPercentageOffset: 1.3,
          );
        }),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.icon, {required this.size, required this.borderColor});
  final IconData icon;
  final double size;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: PieChart.defaultDuration,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            offset: const Offset(3, 3),
            blurRadius: 3,
          ),
        ],
      ),
      child: Center(
        child: Icon(icon, size: size * 0.6, color: borderColor),
      ),
    );
  }
}

class BudgetRadialChart extends StatelessWidget {
  const BudgetRadialChart({super.key});

  @override
  Widget build(BuildContext context) {
    final dbService = DatabaseService();
    
    double totalSpent = dbService.budgets.fold(
      0,
      (sum, item) => sum + item.spent,
    );
    double totalLimit = dbService.budgets.fold(
      0,
      (sum, item) => sum + item.limit,
    );

    if (totalLimit == 0) totalLimit = 1;

    double progress = (totalSpent / totalLimit).clamp(0.0, 1.0);
    bool overBudget = totalSpent > totalLimit;

    Color progressColor = overBudget
        ? Colors.red
        : (progress > 0.8
              ? Colors.orange
              : Theme.of(context).colorScheme.primary);

    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            startDegreeOffset: 270,
            sectionsSpace: 0,
            centerSpaceRadius: 35,
            sections: [
              PieChartSectionData(
                color: progressColor,
                value: totalSpent,
                title: '',
                radius: 12,
                showTitle: false,
              ),
              PieChartSectionData(
                color: Colors.grey.withValues(alpha: 0.1),
                value: (totalLimit - totalSpent).clamp(
                  0,
                  totalLimit,
                ), // Remainder
                title: '',
                radius: 12,
                showTitle: false,
              ),
            ],
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${(progress * 100).toInt()}%',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: progressColor,
              ),
            ),
            Text(
              'Kullanılan',
              style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }
}
