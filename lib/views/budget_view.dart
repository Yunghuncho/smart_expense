import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/expense_controller.dart';
import '../models/expense_model.dart';
import '../configs/app_config.dart';

class BudgetView extends StatelessWidget {
  const BudgetView({super.key});

  @override
  Widget build(BuildContext context) {
    final exp = Get.find<ExpenseController>();
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Budget',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add_rounded,
              color: Color(0xFF6C63FF),
              size: 26,
            ),
            onPressed: () => _showAddBudgetSheet(context, exp),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        final progress = exp.budgetProgress;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF141824),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF1E2433)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month_rounded,
                    color: Color(0xFF6C63FF),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Month: ${exp.currentMonth.value}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _BudgetSummary(exp: exp),
            const SizedBox(height: 24),
            const Text(
              'Category Budgets',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (progress.isEmpty)
              _EmptyBudget(onAdd: () => _showAddBudgetSheet(context, exp))
            else
              ...progress.map((b) => _BudgetCard(data: b)),
            const SizedBox(height: 20),
            _UnbudgetedSection(
              exp: exp,
              onAdd: (cat) => _showAddBudgetSheet(context, exp, preselect: cat),
            ),
          ],
        );
      }),
      bottomNavigationBar: _BudgetBottomNav(),
    );
  }

  void _showAddBudgetSheet(
    BuildContext context,
    ExpenseController exp, {
    String? preselect,
  }) {
    final amountCtrl = TextEditingController();
    String selected = preselect ?? ExpenseModel.expenseCategories.first;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141824),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.of(ctx).viewInsets.bottom + 32,
        ),
        child: StatefulBuilder(
          builder: (ctx, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Set Budget',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Category',
                style: TextStyle(color: Color(0xFF8892A4), fontSize: 13),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: selected,
                dropdownColor: const Color(0xFF1E2433),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF0A0E1A),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF1E2433)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF1E2433)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF6C63FF),
                      width: 1.5,
                    ),
                  ),
                ),
                items: ExpenseModel.expenseCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => selected = v!),
              ),
              const SizedBox(height: 16),
              const Text(
                'Budget Amount (KES)',
                style: TextStyle(color: Color(0xFF8892A4), fontSize: 13),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: '0',
                  hintStyle: const TextStyle(color: Color(0xFF8892A4)),
                  filled: true,
                  fillColor: const Color(0xFF0A0E1A),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF1E2433)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF1E2433)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF6C63FF),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    final amount = double.tryParse(amountCtrl.text.trim());
                    if (amount == null || amount <= 0) return;
                    exp.saveBudget(selected, amount);
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Budget',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetSummary extends StatelessWidget {
  final ExpenseController exp;
  const _BudgetSummary({required this.exp});

  @override
  Widget build(BuildContext context) {
    final totalBudget = exp.budgets.fold(0.0, (s, b) => s + b.amount);
    final totalSpent = exp.totalExpense;
    final remaining = totalBudget - totalSpent;
    final pct =
        totalBudget > 0 ? (totalSpent / totalBudget).clamp(0.0, 1.0) : 0.0;
    final over = totalSpent > totalBudget;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: over
              ? [const Color(0xFF3B0D0D), const Color(0xFF1A0000)]
              : [const Color(0xFF1A1060), const Color(0xFF0D1B4B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF6C63FF).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Monthly Overview',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color:
                      (over ? const Color(0xFFEF4444) : const Color(0xFF10B981))
                          .withValues (alpha: 0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  over ? '⚠ Over Budget' : '✓ Within Budget',
                  style: TextStyle(
                    color: over
                        ? const Color(0xFFEF4444)
                        : const Color(0xFF10B981),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SummaryItem(
                  label: 'Total Budget',
                  value: 'KES ${_fmt(totalBudget)}',
                  color: const Color(0xFF6C63FF),
                ),
              ),
              Expanded(
                child: _SummaryItem(
                  label: 'Spent',
                  value: 'KES ${_fmt(totalSpent)}',
                  color: const Color(0xFFEF4444),
                ),
              ),
              Expanded(
                child: _SummaryItem(
                  label: 'Remaining',
                  value: 'KES ${_fmt(remaining.abs())}',
                  color:
                      over ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: const Color(0xFF1E2433),
              color: over ? const Color(0xFFEF4444) : const Color(0xFF6C63FF),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${(pct * 100).toStringAsFixed(0)}% of budget used',
            style: TextStyle(
              color: Colors.white.withValues (alpha: 0.3),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label, value;
  final Color color;
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF8892A4), fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
}

class _BudgetCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _BudgetCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final double pct = data['percent'];
    final bool over = data['over'];
    final color = over ? const Color(0xFFEF4444) : const Color(0xFF6C63FF);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: over
              ? const Color(0xFFEF4444).withValues(alpha: 0.3)
              : const Color(0xFF1E2433),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                data['category'],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (over)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Over',
                    style: TextStyle(
                      color: Color(0xFFEF4444),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'KES ${_fmt(data['spent'])}',
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                ' / KES ${_fmt(data['budget'])}',
                style: const TextStyle(color: Color(0xFF8892A4), fontSize: 13),
              ),
              const Spacer(),
              Text(
                '${(pct * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: const Color(0xFF1E2433),
              color: color,
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class _UnbudgetedSection extends StatelessWidget {
  final ExpenseController exp;
  final ValueChanged<String> onAdd;
  const _UnbudgetedSection({required this.exp, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final budgeted = exp.budgets.map((b) => b.category).toSet();
    final spending = exp.expenseByCategory;
    final unbudgeted =
        spending.keys.where((c) => !budgeted.contains(c)).toList();
    if (unbudgeted.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'No Budget Set',
          style: TextStyle(
            color: Color(0xFF8892A4),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        ...unbudgeted.map(
          (cat) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF141824),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF1E2433)),
            ),
            child: Row(
              children: [
                Text(
                  cat,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const Spacer(),
                Text(
                  'KES ${_fmt(spending[cat]!)} spent',
                  style: const TextStyle(
                    color: Color(0xFF8892A4),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => onAdd(cat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Set',
                      style: TextStyle(
                        color: Color(0xFF6C63FF),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyBudget extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyBudget({required this.onAdd});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.pie_chart_outline_rounded,
                size: 56,
                color: const Color(0xFF8892A4).withValues (alpha: 0.3),
              ),
              const SizedBox(height: 14),
              const Text(
                'No budgets set yet',
                style: TextStyle(color: Color(0xFF8892A4), fontSize: 15),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: onAdd,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Set First Budget',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
}

class _BudgetBottomNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF141824),
        border: Border(top: BorderSide(color: Color(0xFF1E2433))),
      ),
      child: const Row(
        children: [
          _NavItem(
            icon: Icons.dashboard_rounded,
            label: 'Home',
            route: AppConfig.dashboardRoute,
          ),
          _NavItem(
            icon: Icons.history_rounded,
            label: 'History',
            route: AppConfig.historyRoute,
          ),
          _NavItem(
            icon: Icons.pie_chart_rounded,
            label: 'Budget',
            route: AppConfig.budgetRoute,
          ),
          _NavItem(
            icon: Icons.person_outline_rounded,
            label: 'Profile',
            route: AppConfig.profileRoute,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label, route;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    final active = Get.currentRoute == route;
    return Expanded(
      child: GestureDetector(
        onTap: () => Get.offNamed(route),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color:
                    active ? const Color(0xFF6C63FF) : const Color(0xFF8892A4),
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: active
                      ? const Color(0xFF6C63FF)
                      : const Color(0xFF8892A4),
                  fontSize: 10,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _fmt(double v) => v >= 1000
    ? '${(v / 1000).toStringAsFixed(v % 1000 == 0 ? 0 : 1)}k'
    : v.toStringAsFixed(0);
