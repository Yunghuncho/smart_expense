library app_config;

class AppConfig {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://localhost/smart_expense_api',
  );

  static const String loginUrl      = '$baseUrl/login.php';
  static const String registerUrl   = '$baseUrl/register.php';
  static const String getExpenses   = '$baseUrl/get_expenses.php';
  static const String addExpense    = '$baseUrl/add_expense.php';
  static const String deleteExpense = '$baseUrl/delete_expense.php';
  static const String budgets       = '$baseUrl/budgets.php';

  static const String splashRoute    = '/';
  static const String loginRoute     = '/login';
  static const String registerRoute  = '/register';
  static const String dashboardRoute = '/dashboard';
  static const String addRoute       = '/add';
  static const String historyRoute   = '/history';
  static const String budgetRoute    = '/budget';
  static const String profileRoute   = '/profile';
}
