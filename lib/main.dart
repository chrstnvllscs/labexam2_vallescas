import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const LabExamApp());
}

/// Root application widget configured with a dark theme.
class LabExamApp extends StatelessWidget {
  const LabExamApp({super.key, this.firestore, this.tasksStream});

  /// Optional Firestore instance for dependency injection in tests.
  final FirebaseFirestore? firestore;

  /// Optional stream override for widget testing without Firebase initialization.
  final Stream<QuerySnapshot<Map<String, dynamic>>>? tasksStream;

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF121417);
    const surface = Color(0xFF1E2229);
    const accentTeal = Color(0xFF0E7490);

    return MaterialApp(
      title: 'Labexam2_VALLESCAS',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: accentTeal,
          surface: surface,
          onSurface: Color(0xFFF1F5F9),
          error: Color(0xFFF87171),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: Color(0xFFF1F5F9),
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: TextStyle(
            color: Color(0xFFF1F5F9),
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
      home: TaskListScreen(firestore: firestore, tasksStream: tasksStream),
    );
  }
}

/// Main screen displaying the task input bar and real-time Firestore task list.
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key, this.firestore, this.tasksStream});

  final FirebaseFirestore? firestore;
  final Stream<QuerySnapshot<Map<String, dynamic>>>? tasksStream;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _taskController = TextEditingController();
  String? _inputError;
  bool _isSubmitting = false;

  CollectionReference<Map<String, dynamic>> get _tasksCollection =>
      (widget.firestore ?? FirebaseFirestore.instance).collection('tasks');

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              isError ? const Color(0xFF991B1B) : const Color(0xFF1E293B),
        ),
      );
  }

  Future<void> _addTask() async {
    final trimmed = _taskController.text.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _inputError = 'Please enter a task before adding.';
      });
      return;
    }

    setState(() {
      _inputError = null;
      _isSubmitting = true;
    });

    try {
      await _tasksCollection.add({
        'title': trimmed,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _taskController.clear();
    } catch (e) {
      _showSnackBar('Failed to add task: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _showEditDialog(String docId, String currentTitle) async {
    final editController = TextEditingController(text: currentTitle);
    String? dialogError;

    final updatedTitle = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E2229),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFF2C323B)),
              ),
              title: const Text(
                'Edit Task',
                style: TextStyle(
                  color: Color(0xFFF1F5F9),
                  fontWeight: FontWeight.w600,
                ),
              ),
              content: TextField(
                controller: editController,
                autofocus: true,
                style: const TextStyle(color: Color(0xFFF1F5F9)),
                decoration: InputDecoration(
                  hintText: 'Enter task title...',
                  hintStyle: const TextStyle(color: Color(0xFF8A94A6)),
                  errorText: dialogError,
                  filled: true,
                  fillColor: const Color(0xFF121417),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF2C323B)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF2C323B)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF0E7490),
                      width: 1.5,
                    ),
                  ),
                ),
                onChanged: (_) {
                  if (dialogError != null) {
                    setDialogState(() {
                      dialogError = null;
                    });
                  }
                },
                onSubmitted: (_) {
                  final value = editController.text.trim();
                  if (value.isEmpty) {
                    setDialogState(() {
                      dialogError = 'Task cannot be empty.';
                    });
                    return;
                  }
                  Navigator.of(dialogContext).pop(value);
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0E7490),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    final value = editController.text.trim();
                    if (value.isEmpty) {
                      setDialogState(() {
                        dialogError = 'Task cannot be empty.';
                      });
                      return;
                    }
                    Navigator.of(dialogContext).pop(value);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    editController.dispose();

    if (updatedTitle == null || updatedTitle == currentTitle) return;

    try {
      await _tasksCollection.doc(docId).update({'title': updatedTitle});
    } catch (e) {
      _showSnackBar('Failed to update task: $e', isError: true);
    }
  }

  Future<void> _deleteTask(String docId) async {
    try {
      await _tasksCollection.doc(docId).delete();
    } catch (e) {
      _showSnackBar('Failed to delete task: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Labexam2_VALLESCAS'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _taskController,
                      style: const TextStyle(
                        color: Color(0xFFF1F5F9),
                        fontSize: 15,
                      ),
                      textInputAction: TextInputAction.done,
                      onChanged: (_) {
                        if (_inputError != null) {
                          setState(() {
                            _inputError = null;
                          });
                        }
                      },
                      onSubmitted: (_) => _addTask(),
                      decoration: InputDecoration(
                        hintText: 'Add a new task...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF8A94A6),
                          fontSize: 15,
                        ),
                        errorText: _inputError,
                        filled: true,
                        fillColor: const Color(0xFF1E2229),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 15,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFF2C323B),
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFF0E7490),
                            width: 1.5,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFF87171),
                            width: 1,
                          ),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFF87171),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 52,
                    height: 52,
                    child: Material(
                      color: const Color(0xFF0E7490),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _isSubmitting ? null : _addTask,
                        child: Center(
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 26,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: widget.tasksStream ??
                      _tasksCollection
                          .orderBy('createdAt', descending: false)
                          .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Unable to load tasks.\n${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFFF87171)),
                        ),
                      );
                    }

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF0E7490),
                        ),
                      );
                    }

                    final docs = snapshot.data?.docs ?? [];
                    if (docs.isEmpty) {
                      return const Center(
                        child: Text(
                          'No tasks yet. Add one above!',
                          style: TextStyle(
                            color: Color(0xFF8A94A6),
                            fontSize: 15,
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: docs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        final data = doc.data();
                        final title = (data['title'] as String?) ?? '';

                        return Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E2229),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFF2A2F38),
                              width: 1,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  style: const TextStyle(
                                    color: Color(0xFFE2E8F0),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edit task',
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: Color(0xFF94A3B8),
                                  size: 20,
                                ),
                                onPressed: () =>
                                    _showEditDialog(doc.id, title),
                              ),
                              IconButton(
                                tooltip: 'Delete task',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Color(0xFFF87171),
                                  size: 20,
                                ),
                                onPressed: () => _deleteTask(doc.id),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
