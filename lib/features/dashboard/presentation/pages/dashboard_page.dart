import 'package:flutter/material.dart';
import '../../../../core/database/database_service.dart';
import '../widgets/dashboard_widgets.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dbService = DatabaseService();
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: dbService,
          builder: (context, child) {
            return const SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DashboardHeader(),
                  SizedBox(height: 10),
                  BalanceCard(),
                  SizedBox(height: 10),
                  DashboardChart(),
                  SizedBox(height: 10),
                  RecentTransactions(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
