import 'package:flutter/material.dart';
import '../../main.dart';

class StatsViewModel extends ChangeNotifier {
  String formatTime(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return h > 0 ? "${h}h ${m}m" : "${m}m";
  }

  double get productivityScore {
    if (tasks.isEmpty) return 0.0;
    final completed = tasks.where((t) => t.isCompleted).length;
    return (completed / tasks.length) * 100;
  }

  int get totalTasks => tasks.length;
  int get completedTasks => tasks.where((t) => t.isCompleted).length;
  int get remainingTasks => totalTasks - completedTasks;

  double get efficiency {
    return productivityScore;
  }

  Map<String, int> get weeklyCompletedTasks {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday % 7));
    final Map<String, int> weekly = {};
    final List<String> days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    for (int i = 0; i < 7; i++) {
      weekly[days[i]] = 0;
    }

    for (final task in tasks) {
      final dayDiff = task.scheduledDate.difference(startOfWeek).inDays;

      if (dayDiff >= 0 && dayDiff < 7 && task.isCompleted) {
        final dayName = days[dayDiff];
        weekly[dayName] = weekly[dayName]! + 1;
      }
    }
    return weekly;
  }

  double get averageDailyTasks {
    final values = weeklyCompletedTasks.values.toList();
    return values.isEmpty
        ? 0.0
        : values.reduce((a, b) => a + b) / values.length;
  }

  String get weeklyTrend {
    // Simple trend: compare this week vs last 7 days
    // For now return dynamic '+X%'
    final avgThisWeek = averageDailyTasks;
    return '+${(avgThisWeek * 10).round()}%';
  }

  Duration get totalFocusThisWeek {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday % 7));
    int totalSeconds = 0;
    for (final session in focusSessions) {
      if (session.date.isAfter(startOfWeek)) {
        totalSeconds += session.durationSeconds;
      }
    }
    final duration = Duration(seconds: totalSeconds);
    return duration;
  }

  String get formattedTotalFocus {
    final duration = totalFocusThisWeek;
    final hours = duration.inHours;
    final minutes = (duration.inMinutes % 60);
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }

  double get avgDailyFocusMinutes {
    final minutes = totalFocusThisWeek.inMinutes / 7;
    return minutes;
  }

  int get totalFocusAllTimeMinutes => focusSessions.fold<int>(
    0,
    (sum, session) => sum + (session.durationSeconds ~/ 60),
  );

  String get formattedTotalFocusAllTime => formatTime(totalFocusAllTimeMinutes);

  Map<String, int> get dailyFocusMinutes {
    final Map<String, int> map = {};
    for (final session in focusSessions) {
      final dateKey =
          "${session.date.year}-${session.date.month.toString().padLeft(2, '0')}-${session.date.day.toString().padLeft(2, '0')}";
      map[dateKey] = (map[dateKey] ?? 0) + (session.durationSeconds ~/ 60);
    }
    return map;
  }

  void onNewFocusSession() {
    notifyListeners();
  }

  void onTaskChanged() {
    notifyListeners();
  }

  void refresh() {
    notifyListeners();
  }
}

extension ListAverage<T extends num> on List<T> {
  double get average => fold(0.0, (a, b) => a + b.toDouble()) / length;
}
