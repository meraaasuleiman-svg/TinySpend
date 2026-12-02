import 'package:flutter/material.dart';

import '../app_colors.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.onHome, required this.onAbout});

  final VoidCallback onHome;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 260,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          children: [
            DrawerHeader(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.only(left: 8),
              decoration: const BoxDecoration(color: Colors.white),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'TinySpend',
                      style: TextStyle(
                        color: AppColors.green,
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close menu',
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ],
              ),
            ),
            ListTile(
              title: const Text('Home'),
              tileColor: AppColors.sage,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              onTap: onHome,
            ),
            const SizedBox(height: 8),
            ListTile(title: const Text('About'), onTap: onAbout),
          ],
        ),
      ),
    );
  }
}
