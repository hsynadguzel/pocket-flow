import 'package:flutter/material.dart';
import '../widgets/dashboard_widgets.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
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
        ),
      ),
    );
  }
}
