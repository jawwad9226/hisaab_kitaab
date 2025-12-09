import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hisaab_kitaab/config/theme.dart';
import 'package:hisaab_kitaab/services/database_service.dart';
import 'package:hisaab_kitaab/services/firebase_config.dart';
import 'package:hisaab_kitaab/services/notification_service.dart';
import 'package:hisaab_kitaab/viewmodels/party_viewmodel.dart';
import 'package:hisaab_kitaab/viewmodels/transaction_viewmodel.dart';
import 'package:hisaab_kitaab/viewmodels/sync_viewmodel.dart';
import 'package:hisaab_kitaab/views/home/home_screen.dart' as home;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database
  final dbService = DatabaseService();
  await dbService.initialize();
  
  // Initialize Firebase (Phase 3)
  try {
    await FirebaseConfig.initialize();
  } catch (e) {
    print('Firebase initialization failed: $e');
    // Continue app even if Firebase fails
  }

  // Initialize notifications
  try {
    await NotificationService().initialize();
  } catch (e) {
    print('Notification service initialization failed: $e');
    // Continue app even if notifications fail
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DatabaseService>(create: (_) => DatabaseService()),
        ChangeNotifierProvider(create: (_) => PartyViewModel()),
        ChangeNotifierProvider(create: (_) => TransactionViewModel()),
        ChangeNotifierProvider(create: (_) => SyncViewModel()),
      ],
      child: MaterialApp(
        title: 'Hisaab-Kitaab',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        debugShowCheckedModeBanner: false,
        home: const home.HomeScreen(),
      ),
    );
  }
}
