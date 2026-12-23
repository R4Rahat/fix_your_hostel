import 'package:material_ui/material_ui.dart';

class AdminInsights extends StatefulWidget {
  const AdminInsights({super.key});

  @override
  State<AdminInsights> createState() => _AdminInsightsState();
}

class _AdminInsightsState extends State<AdminInsights> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Text('Hi Insights'));
  }
}
