import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_expense/configs/app_config.dart' as app_config;
import 'controllers/auth_controller.dart';
import 'controllers/expense_controller.dart';
import 'views/login_view.dart';
import 'views/register_view.dart';
import 'views/dashboard_view.dart';
import 'views/add_expense_view.dart';
import 'views/history_view.dart';
import 'views/budget_view.dart';
import 'views/profile_view.dart';

void main() {
  runApp(const SmartExpenseApp());
}

class SmartExpenseApp extends StatelessWidget {
  const SmartExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Smart Expense',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C63FF)),
        useMaterial3: true,
      ),
      initialBinding: BindingsBuilder(() {
        Get.put<AuthController>(AuthController());
      }),
      initialRoute: app_config.AppConfig.loginRoute,
      getPages: [
        GetPage(
          name: app_config.AppConfig.loginRoute,
          page: () => const LoginView(),
          transition: Transition.fadeIn,
        ),
        GetPage(
          name: app_config.AppConfig.registerRoute,
          page: () => const RegisterView(),
          transition: Transition.rightToLeft,
        ),
        GetPage(
          name: app_config.AppConfig.dashboardRoute,
          page: () => const DashboardView(),
          binding: BindingsBuilder(() {
            final uid = Get.find<AuthController>().user.value?.id ?? 1;
            Get.lazyPut<ExpenseController>(
              () => ExpenseController(userId: uid),
              fenix: true,
            );
          }),
          transition: Transition.fadeIn,
        ),
        GetPage(
          name: app_config.AppConfig.addRoute,
          page: () => const AddExpenseView(),
          transition: Transition.downToUp,
        ),
        GetPage(
          name: app_config.AppConfig.historyRoute,
          page: () => const HistoryView(),
          transition: Transition.fadeIn,
        ),
        GetPage(
          name: app_config.AppConfig.budgetRoute,
          page: () => const BudgetView(),
          transition: Transition.fadeIn,
        ),
        GetPage(
          name: app_config.AppConfig.profileRoute,
          page: () => const ProfileView(),
          transition: Transition.fadeIn,
        ),
      ],
    );
  }
}
