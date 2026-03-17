import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/constants/app_sizes.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(StringConstants.dashboardTitle),
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.dashboard,
              size: AppSizes.iconXLarge,
              color: Colors.blue,
            ),
            SizedBox(height: AppSizes.spaceXXLarge),
            Text(
              StringConstants.dashboardWelcome,
              style: const TextStyle(
                fontSize: AppSizes.fontLarge,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: AppSizes.spaceLarge),
            Text(
              StringConstants.dashboardSubtitle,
              style: const TextStyle(
                fontSize: AppSizes.fontSmall,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: AppSizes.spaceMassive),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      StringConstants.dashboardInitializedMessage,
                    ),
                  ),
                );
              },
              child: const Text(StringConstants.getStartedButton),
            ),
          ],
        ),
      ),
    );
  }
}
