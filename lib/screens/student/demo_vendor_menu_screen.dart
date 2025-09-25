import 'package:flutter/material.dart';
import 'premium_vendor_menu_screen_v2.dart';
import '../../services/mock_data_service.dart';

class DemoVendorMenuScreen extends StatelessWidget {
  const DemoVendorMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the first vendor for demo
    final vendors = MockDataService.getVendors();
    final demoVendor = vendors.isNotEmpty ? vendors.first : null;
    
    if (demoVendor == null) {
      return const Scaffold(
        body: Center(
          child: Text('No vendors available'),
        ),
      );
    }
    
    return PremiumVendorMenuScreenV2(vendor: demoVendor);
  }
}
