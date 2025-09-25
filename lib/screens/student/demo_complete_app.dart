import 'package:flutter/material.dart';
import 'premium_main_home_screen_v2.dart';
import 'premium_vendor_menu_screen_v2.dart';
import '../../services/mock_data_service.dart';

class DemoCompleteApp extends StatelessWidget {
  const DemoCompleteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Food Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const DemoHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class DemoHomePage extends StatelessWidget {
  const DemoHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Food Demo'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Campus Food App Demo',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PremiumMainHomeScreenV2(),
                  ),
                );
              },
              child: const Text('Open Home Screen'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                final vendors = MockDataService.getVendors();
                if (vendors.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PremiumVendorMenuScreenV2(
                        vendor: vendors.first,
                      ),
                    ),
                  );
                }
              },
              child: const Text('Open Vendor Menu'),
            ),
          ],
        ),
      ),
    );
  }
}
