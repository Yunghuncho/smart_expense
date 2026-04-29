// lib/views/dashboard_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/expense_controller.dart';
import '../models/expense_model.dart';
import '../configs/app_config.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final exp = Get.find<ExpenseController>();
    final user = auth.user.value!;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Obx(
        () => SafeArea(
          child: RefreshIndicator(
            color: const Color(0xFF6C63FF),
            backgroundColor: const Color(0xFF141824),
            onRefresh: exp.fetchExpenses,
            child: CustomScrollView(
              slivers: [
                // ── App bar ──────────────────────────────────
                SliverAppBar(
                  backgroundColor: const Color(0xFF0A0E1A),
                  floating: true,
                  titleSpacing: 20,
                  title: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFF3B82F6)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            user.initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hi, ${user.firstName}! 👋',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Smart Expense',
                            style: TextStyle(
                              color: Color(0xFF8892A4),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(
                          Icons.person_outline_rounded,
                          color: Color(0xFF8892A4),
                        ),
                        onPressed: () => Get.toNamed(AppConfig.profileRoute),
                      ),
                    ],
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 8),

                      // ── Balance card ─────────────────────────
                      _BalanceCard(exp: exp),
                      const SizedBox(height: 16),

                      // ── Summary row ──────────────────────────
                      Row(
                        children: [
                          Expanded(
                            child: _MiniCard(
                              label: 'Income',
                              amount: exp.totalIncome,
                              color: const Color(0xFF10B981),
                              icon: Icons.south_west_rounded,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _MiniCard(
                              label: 'Expenses',
                              amount: exp.totalExpense,
                              color: const Color(0xFFEF4444),
                              icon: Icons.north_east_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // ── Spending breakdown ───────────────────
                      if (exp.expenseByCategory.isNotEmpty) ...[
                        _SectionHeader(
                          title: 'Top Spending',
                          onTap: () => Get.toNamed(AppConfig.historyRoute),
                        ),
                        const SizedBox(height: 12),
                        _SpendingChart(exp: exp),
                        const SizedBox(height: 24),
                      ],

                      // ── Recent ───────────────────────────────
                      _SectionHeader(
                        title: 'Recent',
                        onTap: () => Get.toNamed(AppConfig.historyRoute),
                      ),
                      const SizedBox(height: 12),
                      if (exp.isLoading.value && exp.expenses.isEmpty)
                        const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF6C63FF),
                          ),
                        )
                      else if (exp.expenses.isEmpty)
                        const _EmptyState()
                      else
                        ...exp.recentFive.map(
                          (e) => _ExpenseTile(e: e, ctrl: exp),
                        ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppConfig.addRoute),
        backgroundColor: const Color(0xFF6C63FF),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Add',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      bottomNavigationBar: const _BottomNav(),
    );
  }
}

// ── Balance card ──────────────────────────────────────────────────────────────
class _BalanceCard extends StatelessWidget {
  final ExpenseController exp;
  const _BalanceCard({required this.exp});

  @override
  Widget build(BuildContext context) {
    final pos = exp.balance >= 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: pos
              ? [const Color(0xFF1A1060), const Color(0xFF0D1B4B)]
              : [const Color(0xFF3B0D0D), const Color(0xFF1A0000)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF6C63FF).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Total Balance',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 13,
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
                      (pos ? const Color(0xFF10B981) : const Color(0xFFEF4444))
                          .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  pos ? '✓ On Track' : '⚠ Over Budget',
                  style: TextStyle(
                    color:
                        pos ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'KES ${_fmt(exp.balance.abs())}',
            style: TextStyle(
              color: pos ? const Color(0xFF6C63FF) : const Color(0xFFEF4444),
              fontSize: 36,
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            pos ? 'Available to spend' : 'Overspent amount',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.3),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Mini summary card ─────────────────────────────────────────────────────────
class _MiniCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final IconData icon;
  const _MiniCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E2433)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF8892A4), fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            'KES ${_fmt(amount)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ── Spending chart ────────────────────────────────────────────────────────────
class _SpendingChart extends StatelessWidget {
  final ExpenseController exp;
  const _SpendingChart({required this.exp});

  @override
  Widget build(BuildContext context) {
    final map = exp.expenseByCategory;
    final total = exp.totalExpense;
    final colors = [
      const Color(0xFF6C63FF),
      const Color(0xFF3B82F6),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFFEF4444),
      const Color(0xFF8B5CF6),
    ];

    if (map.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF141824),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF1E2433)),
        ),
        child: const Center(
          child: Text(
            'No expense data yet',
            style: TextStyle(color: Color(0xFF8892A4)),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1E2433)),
      ),
      child: Column(
        children: map.entries.take(5).toList().asMap().entries.map((entry) {
          final i = entry.key;
          final cat = entry.value;
          final pct = total > 0 ? cat.value / total : 0.0;
          final color = colors[i % colors.length];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      cat.key,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                    const Spacer(),
                    Text(
                      'KES ${_fmt(cat.value)}',
                      style: const TextStyle(
                        color: Color(0xFF8892A4),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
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
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    backgroundColor: const Color(0xFF1E2433),
                    color: color,
                    minHeight: 5,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Section header ────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  const _SectionHeader({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onTap,
          child: const Text(
            'View all',
            style: TextStyle(
              color: Color(0xFF6C63FF),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Expense tile ──────────────────────────────────────────────────────────────
class _ExpenseTile extends StatelessWidget {
  final ExpenseModel e;
  final ExpenseController ctrl;
  const _ExpenseTile({required this.e, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('dash_${e.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Color(0xFFEF4444),
        ),
      ),
      confirmDismiss: (_) async {
        return await Get.dialog<bool>(
              AlertDialog(
                backgroundColor: const Color(0xFF141824),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: const Text(
                  'Delete?',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                content: Text(
                  'Remove "${e.title}"?',
                  style: const TextStyle(color: Color(0xFF8892A4)),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(result: false),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Color(0xFF8892A4)),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Get.back(result: true),
                    child: const Text(
                      'Delete',
                      style: TextStyle(
                        color: Color(0xFFEF4444),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ) ??
            false;
      },
      onDismissed: (_) => ctrl.deleteExpense(e.id!),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF141824),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF1E2433)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: (e.isIncome
                        ? const Color(0xFF10B981)
                        : const Color(0xFFEF4444))
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                e.isIncome
                    ? Icons.south_west_rounded
                    : Icons.north_east_rounded,
                color: e.isIncome
                    ? const Color(0xFF10B981)
                    : const Color(0xFFEF4444),
                size: 17,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${e.category}  ·  ${e.date}',
                    style: const TextStyle(
                      color: Color(0xFF8892A4),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${e.isIncome ? '+' : '-'} KES ${_fmt(e.amount)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: e.isIncome
                    ? const Color(0xFF10B981)
                    : const Color(0xFFEF4444),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bottom nav ────────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  const _BottomNav();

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
  final String label;
  final String route;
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
        onTap: () => Get.offAllNamed(route), // Changed to offAllNamed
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

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.receipt_long_rounded,
                size: 56,
                color: const Color(0xFF8892A4).withValues(alpha: 0.4),
              ),
              const SizedBox(height: 14),
              const Text(
                'No expenses yet',
                style: TextStyle(color: Color(0xFF8892A4), fontSize: 15),
              ),
              const Text(
                'Tap + Add to get started',
                style: TextStyle(color: Color(0xFF8892A4), fontSize: 13),
              ),
            ],
          ),
        ),
      );
}

String _fmt(double v) => v >= 1000
    ? '${(v / 1000).toStringAsFixed(v % 1000 == 0 ? 0 : 1)}k'
    : v.toStringAsFixed(0);
