import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../main.dart';
import '../viewmodels/stats_viewmodel.dart';
import 'geofence_screen.dart';

class NewTaskScreen extends StatefulWidget {
  final Task? task; // Optional task for edit mode
  final int? taskIndex; // Index of task being edited

  @override
  bool get preserveState => true;

  const NewTaskScreen({super.key, this.task, this.taskIndex});

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  String selectedPriority = 'High';
  String selectedCategory = 'Work';
  LatLng? selectedLocation;
  double geofenceRadius = 500;
  bool setReminder = false;
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  final TextEditingController _titleController = TextEditingController();
  bool isEditMode = false;

  @override
  void initState() {
    super.initState();
    // Check if we're in edit mode
    if (widget.task != null) {
      isEditMode = true;
      _titleController.text = widget.task!.title;
      selectedCategory = widget.task!.category;
      selectedPriority = widget.task!.hasIndicator ? 'High' : 'Low';
      selectedDate = widget.task!.scheduledDate;
      // Parse the time if needed
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _saveTask(BuildContext context) {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a task title')),
      );
      return;
    }

    Provider.of<StatsViewModel>(context, listen: false).onTaskChanged();

    // Get category icon based on selected category
    IconData categoryIcon;

    switch (selectedCategory) {
      case 'Work':
        categoryIcon = Icons.work_outline;
        break;
      case 'Home':
        categoryIcon = Icons.home_outlined;
        break;
      default:
        categoryIcon = Icons.person_outline;
    }

    // Format time
    String formattedTime = selectedTime.format(context);

    if (isEditMode && widget.taskIndex != null) {
      // Update existing task
      tasks[widget.taskIndex!] = Task(
        title: _titleController.text.trim(),
        time: formattedTime,
        category: selectedCategory,
        hasIndicator: selectedPriority == 'High',
        categoryIcon: categoryIcon,
        createdDate: tasks[widget.taskIndex!].createdDate,
        scheduledDate: selectedDate,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task updated successfully!')),
      );
    } else {
      // Create new task
      final newTask = Task(
        title: _titleController.text.trim(),
        time: formattedTime,
        category: selectedCategory,
        hasIndicator: selectedPriority == 'High',
        categoryIcon: categoryIcon,
        createdDate: DateTime.now(),
        scheduledDate: selectedDate,
      );

      // Add to global tasks list
      tasks.add(newTask);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Task added successfully!')));
    }

    // Navigate back
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Colors.grey, fontSize: 18),
                    ),
                  ),
                  Text(
                    isEditMode ? 'Edit Task' : 'New Task',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF415058),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _saveTask(context),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        color: Color(0xFF007AFF),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Task Title
              _buildLabel('TASK TITLE'),
              _buildCard(
                child: TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: 'What needs to be done?',
                    hintStyle: TextStyle(color: Colors.grey.withOpacity(0.5)),
                    border: InputBorder.none,
                    suffixIcon: const Icon(
                      Icons.edit_outlined,
                      color: Colors.grey,
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Description
              _buildLabel('DESCRIPTION'),
              _buildCard(
                child: TextField(
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Add details, notes, or subtasks...',
                    hintStyle: TextStyle(color: Colors.grey.withOpacity(0.5)),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Date & Time
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _selectDate(context),
                      child: _buildInfoCard(
                        Icons.calendar_today_outlined,
                        'Date',
                        '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _selectTime(context),
                      child: _buildInfoCard(
                        Icons.access_time,
                        'Time',
                        selectedTime.format(context),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Priority
              _buildLabel('PRIORITY'),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: ['Low', 'Medium', 'High'].map((p) {
                    bool isSelected = selectedPriority == p;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => selectedPriority = p),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                    ),
                                  ]
                                : [],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (isSelected && p == 'High')
                                const Icon(
                                  Icons.flag,
                                  color: Colors.red,
                                  size: 16,
                                ),
                              if (isSelected && p == 'Medium')
                                const SizedBox(width: 4),
                              if (isSelected && p == 'Low')
                                const Icon(
                                  Icons.flag,
                                  color: Colors.green,
                                  size: 16,
                                ),
                              if (isSelected && p == 'Low')
                                const SizedBox(width: 4),
                              Text(
                                p,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? (p == 'High'
                                            ? Colors.red
                                            : p == 'Medium'
                                            ? Colors.amber
                                            : Colors.green)
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Category
              _buildLabel('CATEGORY'),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: ['Work', 'Home', 'Personal'].map((c) {
                    bool isSelected = selectedCategory == c;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => selectedCategory = c),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                    ),
                                  ]
                                : [],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                c == 'Work'
                                    ? Icons.work_outline
                                    : c == 'Home'
                                    ? Icons.home_outlined
                                    : Icons.person_outline,
                                size: 16,
                                color: isSelected
                                    ? const Color(0xFF007AFF)
                                    : Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                c,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? const Color(0xFF007AFF)
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Location Button
              GestureDetector(
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GeofenceScreen(),
                    ),
                  );
                  if (result != null && result is Map<String, dynamic>) {
                    setState(() {
                      selectedLocation = result['location'] as LatLng?;
                      geofenceRadius = result['radius'] as double;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Attach Location',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            if (selectedLocation != null)
                              Text(
                                'Lat: ${selectedLocation!.latitude.toStringAsFixed(4)}, Lng: ${selectedLocation!.longitude.toStringAsFixed(4)} (${geofenceRadius.toInt()}m)',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              )
                            else
                              const Text(
                                'Tap to select location',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Reminder Toggle
              _buildToggleRow(
                Icons.notifications_none,
                'Set Reminder',
                setReminder,
                (v) => setState(() => setReminder = v),
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _saveTask(context),
                  icon: const Icon(Icons.save_outlined),
                  label: const Text(
                    'Save Task',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF415058),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey.withOpacity(0.6),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFECEEF1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.grey, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.grey.withOpacity(0.6),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow(
    IconData icon,
    String title,
    bool value,
    Function(bool) onChanged,
  ) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const Spacer(),
        CupertinoSwitch(
          value: value,
          activeColor: const Color(0xFF007AFF),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );
    if (picked != null && picked != selectedTime) {
      setState(() {
        selectedTime = picked;
      });
    }
  }
}
