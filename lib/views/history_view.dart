import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/expense_controller.dart';
import '../models/expense_model.dart';
import '../configs/app_config.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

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
          'History',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF8892A4)),
            onPressed: exp.fetchExpenses,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Obx(
            () => Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: ['all', 'income', 'expense'].map((f) {
                  final active = exp.filterType.value == f;
                  final colors = {
                    'all': const Color(0xFF6C63FF),
                    'income': const Color(0xFF10B981),
                    'expense': const Color(0xFFEF4444),
                  };
                  final color = colors[f]!;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => exp.filterType.value = f,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? color.withValues(alpha: 0.15)
                              : const Color(0xFF141824),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: active ? color : const Color(0xFF1E2433),
                          ),
                        ),
                        child: Text(
                          f[0].toUpperCase() + f.substring(1),
                          style: TextStyle(
                            color: active ? color : const Color(0xFF8892A4),
                            fontWeight:
                                active ? FontWeight.bold : FontWeight.normal,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              final list = exp.filtered;
              if (exp.isLoading.value && list.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
                );
              }
              if (list.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.receipt_long_rounded,
                        size: 52,
                        color: const Color(0xFF8892A4).withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Nothing here yet',
                        style: TextStyle(color: Color(0xFF8892A4)),
                      ),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                itemCount: list.length,
                itemBuilder: (_, i) => _HistoryTile(e: list[i], ctrl: exp),
              );
            }),
          ),
        ],
      ),
      bottomNavigationBar: const _HistoryBottomNav(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed(AppConfig.addRoute),
        backgroundColor: const Color(0xFF6C63FF),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final ExpenseModel e;
  final ExpenseController ctrl;
  const _HistoryTile({required this.e, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('hist_${e.id}'),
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
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
        ) ?? false;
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
                  if (e.note != null && e.note!.isNotEmpty)
                    Text(
                      e.note!,
                      style: const TextStyle(
                        color: Color(0xFF8892A4),
                        fontSize: 11,
                      ),
                      overflow: TextOverflow.ellipsis,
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

class _HistoryBottomNav extends StatelessWidget {
  const _HistoryBottomNav();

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
        onTap: () => Get.offAllNamed(route),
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
