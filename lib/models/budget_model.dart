// lib/models/budget_model.dart

class BudgetModel {
  final int id;
  final int userId;
  final String category;
  final double amount;
  final String month;

  const BudgetModel({
    required this.id,
    required this.userId,
    required this.category,
    required this.amount,
    required this.month,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> j) => BudgetModel(
    id: int.parse(j['id'].toString()),
    userId: int.parse(j['user_id'].toString()),
    category: j['category'] ?? '',
    amount: double.parse(j['amount'].toString()),
    month: j['month'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'category': category,
    'amount': amount,
    'month': month,
  };
}
