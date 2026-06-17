import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Core Services Imports
import 'package:smart_expense_tracker/core/services/database_service.dart';
import 'package:smart_expense_tracker/core/services/notification_service.dart';

// Clean Architecture Components & Feature Imports (Auth Feature)
import 'package:smart_expense_tracker/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:smart_expense_tracker/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:smart_expense_tracker/features/auth/domain/usecases/auto_login_usecase.dart';
import 'package:smart_expense_tracker/features/auth/domain/usecases/login_usecase.dart';
import 'package:smart_expense_tracker/features/auth/domain/usecases/logout_usecase.dart';
import 'package:smart_expense_tracker/features/auth/domain/usecases/register_usecase.dart';
import 'package:smart_expense_tracker/features/auth/presentation/providers/auth_provider.dart';
import 'package:smart_expense_tracker/features/auth/presentation/screens/login_screen.dart';
import 'package:smart_expense_tracker/features/auth/dashboard/presentation/screens/dummy_dashboard_screen.dart';

// Expense, Income & Budget Modules Provider Imports
import 'package:smart_expense_tracker/presentation/providers/expense_provider.dart';
import 'package:smart_expense_tracker/presentation/providers/income_provider.dart';
import 'package:smart_expense_tracker/presentation/providers/budget_provider.dart';
import 'package:smart_expense_tracker/presentation/providers/filter_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Core Databases and Notification Engine
    await DatabaseService.init();
    await NotificationService.init(); // 👈 Notification service yahin se schedule handle karegi
  } catch (e) {
    debugPrint("Services Initialization Error: $e");
  }

  runApp(const SmartExpenseTrackerApp());
}

class SmartExpenseTrackerApp extends StatelessWidget {
  const SmartExpenseTrackerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localDataSource = AuthLocalDataSourceImpl();
    final authRepository = AuthRepositoryImpl(localDataSource: localDataSource);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            registerUseCase: RegisterUseCase(authRepository),
            loginUseCase: LoginUseCase(authRepository),
            logoutUseCase: LogoutUseCase(authRepository),
            autoLoginUseCase: AutoLoginUseCase(authRepository),
          )..checkAuthentication(),
        ),
        ChangeNotifierProvider<ExpenseProvider>(
          create: (_) => ExpenseProvider(),
        ),
        ChangeNotifierProvider<IncomeProvider>(
          create: (_) => IncomeProvider(),
        ),
        ChangeNotifierProvider<BudgetProvider>(
          create: (_) => BudgetProvider(),
        ),
        ChangeNotifierProvider<FilterProvider>(
          create: (_) => FilterProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Smart Expense Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const AuthenticationSessionGate(),
      ),
    );
  }
}

class AuthenticationSessionGate extends StatelessWidget {
  const AuthenticationSessionGate({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.blue),
              SizedBox(height: 16),
              Text(
                "Loading Secure Storage...",
                style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
              )
            ],
          ),
        ),
      );
    }

    if (authProvider.isAuthenticated) {
      return const DummyDashboardScreen();
    }

    return const LoginScreen();
  }
}