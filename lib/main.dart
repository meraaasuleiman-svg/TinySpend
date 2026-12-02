import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'data/database_helper.dart';
import 'data/purchase_store.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(TinySpendApp(store: DatabaseHelper.instance));
}

class TinySpendApp extends StatelessWidget {
  const TinySpendApp({super.key, required this.store});

  final PurchaseStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TinySpend',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: AppColors.green,
          onSurface: AppColors.text,
          error: AppColors.red,
        ),
        scaffoldBackgroundColor: AppColors.cream,
        appBarTheme: const AppBarThemeData(
          backgroundColor: AppColors.appBar,
          foregroundColor: AppColors.text,
          centerTitle: true,
          toolbarHeight: 64,
          scrolledUnderElevation: 0,
          titleTextStyle: TextStyle(
            color: AppColors.text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.green,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          ),
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
      ),
      home: HomeScreen(store: store),
    );
  }
}
