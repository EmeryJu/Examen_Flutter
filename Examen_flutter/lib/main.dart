import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/api_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/dashboard/providers/dashboard_provider.dart';
import 'features/transfers/providers/transfer_provider.dart';
import 'features/bills/providers/bills_provider.dart';
import 'features/history/providers/history_provider.dart';
import 'features/splash/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authProvider = AuthProvider();
  await authProvider.init();

  runApp(BadWalletApp(authProvider: authProvider));
}

class BadWalletApp extends StatelessWidget {
  final AuthProvider authProvider;

  const BadWalletApp({super.key, required this.authProvider});

  @override
  Widget build(BuildContext context) {
    final api = ApiService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        Provider<ApiService>.value(value: api),
        ChangeNotifierProvider(create: (_) => DashboardProvider(api)),
        ChangeNotifierProvider(create: (_) => TransferProvider(api)),
        ChangeNotifierProvider(create: (_) => BillsProvider(api)),
        ChangeNotifierProvider(create: (_) => HistoryProvider(api)),
      ],
      child: MaterialApp(
        title: 'BadWallet',
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
      ),
    );
  }
}
