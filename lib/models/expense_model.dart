//cat > lib/models/expense_model.dart << 'EOF'
class ExpenseModel {
  final int? id;
  final int userId;
  final String title;
  final double amount;
  final String type; // 'income' or 'expense'
  final String category;
  final String date;
  final String? note;
  final String? createdAt;

  ExpenseModel({
    this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note,
    this.createdAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'],
      userId: json['user_id'] ?? 0,
      title: json['title'] ?? '',
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      type: json['type'] ?? 'expense',
      category: json['category'] ?? '',
      date: json['date'] ?? '',
      note: json['note'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'date': date,
      'note': note,
      'created_at': createdAt,
    };
  }

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';

  // Predefined categories for dropdowns
  static List<String> expenseCategories = [
    'Food',
    'Housing',
    'Transport',
    'Utilities',
    'Entertainment',
    'Health',
    'Education',
    'Shopping',
    'Other'
  ];

  static List<String> incomeCategories = [
    'Salary',
    'Freelance',
    'Business',
    'Investment',
    'Gift',
    'Other'
  ];
}
//EOF
