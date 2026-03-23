import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'splash_screen.dart';
import 'screens/task_home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/landing_screen.dart';
import 'viewmodels/stats_viewmodel.dart';

void main() {
  runApp(const PlannoApp());
}

class PlannoApp extends StatelessWidget {
  const PlannoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<StatsViewModel>(
      create: (context) => StatsViewModel(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Planno',
        theme: ThemeData(
          fontFamily: 'Roboto',
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}

class Task {
  final String title;
  final String time;
  final String category;
  final bool hasIndicator;
  final IconData categoryIcon;
  final DateTime createdDate;
  final DateTime scheduledDate;
  DateTime? completedDate;
  bool isCompleted;

  Task({
    required this.title,
    required this.time,
    required this.category,
    this.hasIndicator = false,
    required this.categoryIcon,
    required this.createdDate,
    required this.scheduledDate,
    this.completedDate,
    this.isCompleted = false,
  });
}

List<Task> tasks = [];

class FocusSession {
  final int id;
  final int durationSeconds;
  final DateTime date;
  final String? associatedTaskTitle;

  FocusSession({
    required this.id,
    required this.durationSeconds,
    required this.date,
    this.associatedTaskTitle,
  });
}

List<FocusSession> focusSessions = [];
