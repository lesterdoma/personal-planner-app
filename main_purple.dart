import 'package:flutter/material.dart';

void main() => runApp(const PlannerApp());

// ---------------------------------------------------------------------------
// Colors
// ---------------------------------------------------------------------------
const Color kPurple = Color(0xFF9D5FE0);
const Color kLilac = Color(0xFFF0E4FB);
const Color kLilacDark = Color(0xFFE2CCF7);
const Color kText = Color(0xFF2B2B33);
const Color kHint = Color(0xFF9A9AA5);
const Color kBorder = Color(0xFFCFC5DB);

Color priorityColor(String p) {
  switch (p) {
    case 'High':
      return const Color(0xFFE5566D);
    case 'Medium':
      return const Color(0xFFF5A623);
    default:
      return const Color(0xFF3DAE7B);
  }
}

// ---------------------------------------------------------------------------
// Task model
// ---------------------------------------------------------------------------
class Task {
  String title;
  String description;
  String priority;
  bool completed;

  Task({
    required this.title,
    required this.description,
    required this.priority,
    this.completed = false,
  });
}

// ---------------------------------------------------------------------------
// Root app
// ---------------------------------------------------------------------------
class PlannerApp extends StatelessWidget {
  const PlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personal Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: kPurple,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const HomeScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// HOME SCREEN – greeting, progress, date chips, task list
// ---------------------------------------------------------------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Task> tasks = [
    Task(
        title: 'Morning Workout',
        description: 'Exercise and stretching',
        priority: 'Medium',
        completed: true),
    Task(
        title: 'Check Messages',
        description: 'Review and reply to messages',
        priority: 'Low'),
    Task(
        title: 'Finish Lab Activity 4',
        description: 'Complete the Flutter planner app',
        priority: 'High'),
  ];

  int selectedDay = 0;

  static const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December'
  ];

  void refresh() => setState(() {});

  String get greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning!';
    if (h < 18) return 'Good afternoon!';
    return 'Good evening!';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final done = tasks.where((t) => t.completed).length;
    final total = tasks.length;

    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        backgroundColor: kPurple,
        foregroundColor: Colors.white,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onPressed: () {
          // Navigator.push – open the New Task screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  TaskCreationScreen(tasks: tasks, onChanged: refresh),
            ),
          );
        },
        child: const Icon(Icons.add, size: 30),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ---------- Purple header ----------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: const BoxDecoration(
                color: kPurple,
                borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24), bottom: Radius.circular(4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.event_note_rounded,
                          color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text('Personal Planner',
                          style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    greeting,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${weekdays[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : done / total,
                      minHeight: 12,
                      backgroundColor: Colors.white.withValues(alpha: 0.35),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('$done/$total  Tasks completed',
                      style: const TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ---------- Date chips ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: List.generate(4, (i) {
                  final d = now.add(Duration(days: i));
                  final sel = i == selectedDay;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => selectedDay = i),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: sel ? kPurple : kLilac,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            Text('${d.day}',
                                style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: sel ? Colors.white : kText)),
                            Text(weekdays[d.weekday - 1],
                                style: TextStyle(
                                    color: sel ? Colors.white : kText)),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 14),

            // ---------- My Tasks ----------
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('My Tasks',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: kText)),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: tasks.isEmpty
                  ? const Center(
                      child: Text('No tasks yet. Tap + to add one.',
                          style: TextStyle(color: kHint)))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final t = tasks[index];
                        return GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TaskSummaryScreen(
                                  task: t, onChanged: refresh),
                            ),
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: kLilac,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 72,
                                  child: Text(
                                    t.priority,
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: priorityColor(t.priority)),
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.title,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: kText,
                                          decoration: t.completed
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                      Text(
                                        t.description.isEmpty
                                            ? 'No description'
                                            : t.description,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 12, color: kText),
                                      ),
                                    ],
                                  ),
                                ),
                                Checkbox(
                                  value: t.completed,
                                  activeColor: kPurple,
                                  onChanged: (v) {
                                    setState(() {
                                      t.completed = v ?? false;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SCREEN 1 – Task Creation Screen ("New Task")
// ---------------------------------------------------------------------------
class TaskCreationScreen extends StatefulWidget {
  final List<Task> tasks;
  final VoidCallback onChanged;

  const TaskCreationScreen(
      {super.key, required this.tasks, required this.onChanged});

  @override
  State<TaskCreationScreen> createState() => _TaskCreationScreenState();
}

class _TaskCreationScreenState extends State<TaskCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  final List<String> _priorities = ['Low', 'Medium', 'High'];
  String _selectedPriority = 'Low';
  Task? _saved; // the task created from this form

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    setState(() {
      _titleController.clear();
      _descController.clear();
      _selectedPriority = 'Low';
      _saved = null;
    });
  }

  Future<void> _saveTask() async {
    // Form validation – title must not be empty
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a task title.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_saved == null) {
      _saved = Task(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        priority: _selectedPriority,
      );
      widget.tasks.add(_saved!);
    } else {
      _saved!
        ..title = _titleController.text.trim()
        ..description = _descController.text.trim()
        ..priority = _selectedPriority;
    }
    widget.onChanged();

    // Navigator.push – go to Task Summary Screen with the task data
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            TaskSummaryScreen(task: _saved!, onChanged: widget.onChanged),
      ),
    );

    if (completed == true && mounted) {
      _clearForm();
    }
  }

  InputDecoration _deco(String hint, {String? label, IconData? suffix}) {
    OutlineInputBorder b(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: c),
        );
    return InputDecoration(
      hintText: hint,
      labelText: label,
      labelStyle: const TextStyle(color: kText),
      hintStyle: const TextStyle(color: kHint),
      suffixIcon: suffix == null ? null : Icon(suffix, color: kHint),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: b(kBorder),
      enabledBorder: b(kBorder),
      focusedBorder: b(kPurple),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kText),
          // Navigator.pop – back to the home screen
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Personal Planner',
            style: TextStyle(
                color: kText, fontWeight: FontWeight.w700, fontSize: 20)),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Clear form',
            icon: const Icon(Icons.refresh_rounded, color: kText),
            onPressed: _clearForm,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // "New Task" card
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 22, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lightbulb_outline, color: kPurple),
                      SizedBox(width: 12),
                      Text('New Task',
                          style: TextStyle(fontSize: 20, color: kText)),
                      SizedBox(width: 12),
                      Icon(Icons.keyboard_arrow_down, color: kPurple),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Task title
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: kText),
                cursorColor: kPurple,
                textInputAction: TextInputAction.next,
                decoration: _deco('Task Title', suffix: Icons.mic),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Task title cannot be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Task description
              TextFormField(
                controller: _descController,
                style: const TextStyle(color: kText),
                cursorColor: kPurple,
                maxLines: 4,
                decoration: _deco('Task Description', suffix: Icons.mic),
              ),
              const SizedBox(height: 16),

              // Priority dropdown
              DropdownButtonFormField<String>(
                key: ValueKey(_selectedPriority),
                initialValue: _selectedPriority,
                style: const TextStyle(color: kText, fontSize: 16),
                icon: const Icon(Icons.keyboard_arrow_down_rounded,
                    color: kText),
                decoration: _deco('', label: 'Priority'),
                items: _priorities.map((priority) {
                  return DropdownMenuItem(
                    value: priority,
                    child: Row(
                      children: [
                        Icon(Icons.circle,
                            size: 12, color: priorityColor(priority)),
                        const SizedBox(width: 10),
                        Text(priority),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPriority = value!;
                  });
                },
              ),
              const SizedBox(height: 28),

              // Save Task button
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: kPurple.withValues(alpha: 0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _saveTask,
                    style: FilledButton.styleFrom(
                      backgroundColor: kPurple,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Save Task',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _clearForm,
                  icon: const Icon(Icons.clear_all_rounded),
                  label: const Text('Clear Form'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kText,
                    side: const BorderSide(color: kBorder),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SCREEN 2 – Task Summary Screen
// ---------------------------------------------------------------------------
class TaskSummaryScreen extends StatefulWidget {
  final Task task;
  final VoidCallback onChanged;

  const TaskSummaryScreen(
      {super.key, required this.task, required this.onChanged});

  @override
  State<TaskSummaryScreen> createState() => _TaskSummaryScreenState();
}

class _TaskSummaryScreenState extends State<TaskSummaryScreen> {
  Task get task => widget.task;

  Future<void> _toggleComplete() async {
    if (task.completed) {
      setState(() {
        task.completed = !task.completed;
      });
      widget.onChanged();
      return;
    }

    // Confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Completed?'),
        content: const Text('Are you sure this task is done?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: kHint)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kPurple),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        task.completed = true;
      });
      widget.onChanged();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task marked as completed!'),
          backgroundColor: Color(0xFF3DAE7B),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pColor = priorityColor(task.priority);
    final statusColor =
        task.completed ? const Color(0xFF3DAE7B) : const Color(0xFFF5A623);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Purple header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(8, 8, 24, 24),
                decoration: const BoxDecoration(
                  color: kPurple,
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24), bottom: Radius.circular(4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white),
                      onPressed: () => Navigator.pop(context, task.completed),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 12),
                      child: Text('Task Summary',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status banner
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: statusColor),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            task.completed
                                ? Icons.check_circle_rounded
                                : Icons.hourglass_bottom_rounded,
                            color: statusColor,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            task.completed
                                ? 'Status: Completed'
                                : 'Status: Pending',
                            style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    const _SectionLabel('Task Title'),
                    _InfoBox(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          color: kText,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          decoration: task.completed
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    const _SectionLabel('Task Description'),
                    _InfoBox(
                      child: Text(
                        task.description.isEmpty
                            ? 'No description provided.'
                            : task.description,
                        style: const TextStyle(
                            color: kText, fontSize: 16, height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 18),

                    const _SectionLabel('Task Priority'),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: pColor.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.flag_rounded, color: pColor, size: 18),
                          const SizedBox(width: 6),
                          Text(task.priority,
                              style: TextStyle(
                                  color: pColor,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _toggleComplete,
                        icon: Icon(
                            task.completed ? Icons.undo : Icons.check_rounded),
                        label: Text(
                          task.completed
                              ? 'Completed (tap to undo)'
                              : 'Mark as Completed',
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w600),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: task.completed
                              ? const Color(0xFF3DAE7B)
                              : kPurple,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        // Navigator.pop – return to the previous screen
                        onPressed: () => Navigator.pop(context, task.completed),
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('Back to Edit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kText,
                          side: const BorderSide(color: kBorder),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: const TextStyle(
              color: kText, fontSize: 16, fontWeight: FontWeight.w600)),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final Widget child;
  const _InfoBox({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kLilac,
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }
}
