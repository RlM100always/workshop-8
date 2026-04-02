// ============================================================
// ICT107 Workshop 8 - Client-side Data Management
// Flutter App: Local SQLite Database + JSON Import
// ============================================================
// Task 1: GitHub repository setup (documented in README.md)
// Task 2: SQLite CRUD operations + JSON file import
// ============================================================

import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'student_model.dart';
import 'json_import_page.dart';

void main() {
  runApp(const Workshop8App());
}

/// Root widget for the Workshop 8 app.
class Workshop8App extends StatelessWidget {
  const Workshop8App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ICT107 Workshop 8 – SQLite & JSON',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

/// Home page showing bottom navigation between SQLite and JSON Import screens.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  // Two main tabs: SQLite CRUD and JSON Import
  static const List<Widget> _pages = [
    SQLitePage(),
    JsonImportPage(),
  ];

  void _onTabTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onTabTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storage),
            label: 'SQLite CRUD',
          ),
          NavigationDestination(
            icon: Icon(Icons.file_open),
            label: 'JSON Import',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SQLite CRUD Page
// ============================================================

/// Displays the list of students from SQLite and allows full CRUD operations.
class SQLitePage extends StatefulWidget {
  const SQLitePage({super.key});

  @override
  State<SQLitePage> createState() => _SQLitePageState();
}

class _SQLitePageState extends State<SQLitePage> {
  // Database helper singleton for all SQLite operations
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Student> _students = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStudents(); // Load existing records on startup
  }

  /// Fetch all students from SQLite database.
  Future<void> _loadStudents() async {
    setState(() => _isLoading = true);
    final students = await _dbHelper.getAllStudents();
    setState(() {
      _students = students;
      _isLoading = false;
    });
  }

  /// Show dialog to CREATE or UPDATE a student record.
  Future<void> _showStudentDialog({Student? student}) async {
    final nameController = TextEditingController(text: student?.name ?? '');
    final courseController =
        TextEditingController(text: student?.course ?? 'ICT107');
    final gradeController = TextEditingController(text: student?.grade ?? '');
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(student == null ? 'Add Student' : 'Edit Student'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Name field
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 10),
              // Course field
              TextFormField(
                controller: courseController,
                decoration: const InputDecoration(
                  labelText: 'Course',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Course is required' : null,
              ),
              const SizedBox(height: 10),
              // Grade field
              TextFormField(
                controller: gradeController,
                decoration: const InputDecoration(
                  labelText: 'Grade',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Grade is required' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final s = Student(
                  id: student?.id,
                  name: nameController.text.trim(),
                  course: courseController.text.trim(),
                  grade: gradeController.text.trim(),
                );
                if (student == null) {
                  // CREATE: Insert new record
                  await _dbHelper.insertStudent(s);
                } else {
                  // UPDATE: Update existing record
                  await _dbHelper.updateStudent(s);
                }
                if (ctx.mounted) Navigator.pop(ctx);
                await _loadStudents(); // Refresh list
              }
            },
            child: Text(student == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  /// DELETE a student after confirmation.
  Future<void> _deleteStudent(Student student) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Delete "${student.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child:
                const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _dbHelper.deleteStudent(student.id!);
      await _loadStudents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SQLite CRUD – Students'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadStudents,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _students.isEmpty
              ? const Center(
                  child: Text(
                    'No students found.\nTap + to add one.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _students.length,
                  itemBuilder: (context, index) {
                    final s = _students[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        // Avatar with first letter of name
                        leading: CircleAvatar(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary,
                          child: Text(
                            s.name.isNotEmpty
                                ? s.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(s.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            'Course: ${s.course}   |   Grade: ${s.grade}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // EDIT (UPDATE) button
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              tooltip: 'Edit',
                              onPressed: () =>
                                  _showStudentDialog(student: s),
                            ),
                            // DELETE button
                            IconButton(
                              icon:
                                  const Icon(Icons.delete, color: Colors.red),
                              tooltip: 'Delete',
                              onPressed: () => _deleteStudent(s),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      // FAB to add new student (CREATE)
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showStudentDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Student'),
      ),
    );
  }
}