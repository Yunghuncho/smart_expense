// lib/views/add_expense_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/expense_controller.dart';
import '../models/expense_model.dart';

class AddExpenseView extends StatefulWidget {
  const AddExpenseView({super.key});
  @override
  State<AddExpenseView> createState() => _AddExpenseViewState();
}

class _AddExpenseViewState extends State<AddExpenseView> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  String _type = 'expense';
  String _category = ExpenseModel.expenseCategories.first;
  DateTime _date = DateTime.now();

  List<String> get _cats => _type == 'income'
      ? ExpenseModel.incomeCategories
      : ExpenseModel.expenseCategories;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final p = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF6C63FF),
            surface: Color(0xFF141824),
          ),
        ),
        child: child!,
      ),
    );
    if (p != null) setState(() => _date = p);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ctrl = Get.find<ExpenseController>();
    final userId = Get.find<AuthController>().user.value!.id;
    final ok = await ctrl.addExpense(
      ExpenseModel(
        id: 0,
        userId: userId,
        title: _titleCtrl.text.trim(),
        amount: double.parse(_amountCtrl.text.trim()),
        type: _type,
        category: _category,
        date:
            '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
        note: _noteCtrl.text.trim(),
      ),
    );
    if (ok) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: Get.back,
        ),
        title: const Text(
          'New Entry',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Type toggle ──────────────────────────────────
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF141824),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF1E2433)),
                ),
                child: Row(
                  children: [
                    _TypeTab(
                      label: 'Expense',
                      value: 'expense',
                      selected: _type,
                      color: const Color(0xFFEF4444),
                      onTap: (v) => setState(() {
                        _type = v;
                        _category = _cats.first;
                      }),
                    ),
                    _TypeTab(
                      label: 'Income',
                      value: 'income',
                      selected: _type,
                      color: const Color(0xFF10B981),
                      onTap: (v) => setState(() {
                        _type = v;
                        _category = _cats.first;
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _label('Title'),
              _field(
                ctrl: _titleCtrl,
                hint: 'e.g. Lunch, Salary…',
                validator: (v) => v!.isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 16),

              _label('Amount (KES)'),
              _field(
                ctrl: _amountCtrl,
                hint: '0',
                type: TextInputType.number,
                validator: (v) {
                  if (v!.isEmpty) return 'Enter amount';
                  if (double.tryParse(v) == null) return 'Numbers only';
                  if (double.parse(v) <= 0) return 'Must be > 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              _label('Category'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _cats.map((cat) {
                  final active = cat == _category;
                  return GestureDetector(
                    onTap: () => setState(() => _category = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xFF6C63FF)
                            : const Color(0xFF141824),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: active
                              ? const Color(0xFF6C63FF)
                              : const Color(0xFF1E2433),
                        ),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: active
                              ? Colors.white
                              : const Color(0xFF8892A4),
                          fontWeight: active
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              _label('Date'),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141824),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF1E2433)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        color: Color(0xFF6C63FF),
                        size: 17,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFF8892A4),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _label('Note (optional)'),
              _field(ctrl: _noteCtrl, hint: 'Add a note…', maxLines: 2),
              const SizedBox(height: 32),

              Obx(() {
                final loading = Get.find<ExpenseController>().isLoading.value;
                return SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: loading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      disabledBackgroundColor: const Color(
                        0xFF6C63FF,
                      ).withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            'Save Entry',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      t,
      style: const TextStyle(
        color: Color(0xFF8892A4),
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    ),
  );

  Widget _field({
    required TextEditingController ctrl,
    required String hint,
    TextInputType type = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) => TextFormField(
    controller: ctrl,
    keyboardType: type,
    maxLines: maxLines,
    validator: validator,
    style: const TextStyle(color: Colors.white, fontSize: 15),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF8892A4)),
      filled: true,
      fillColor: const Color(0xFF141824),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
        borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
      errorStyle: const TextStyle(color: Color(0xFFEF4444)),
    ),
  );
}

class _TypeTab extends StatelessWidget {
  final String label, value, selected;
  final Color color;
  final ValueChanged<String> onTap;
  const _TypeTab({
    required this.label,
    required this.value,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final active = selected == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: active ? color.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: active ? color : const Color(0xFF8892A4),
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}
