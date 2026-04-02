// ============================================================
// json_import_page.dart
// Task 2: Import students from a local JSON asset file into SQLite
// ============================================================

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'database_helper.dart';
import 'student_model.dart';

/// Page for importing student records from a JSON asset file into SQLite.
class JsonImportPage extends StatefulWidget {
  const JsonImportPage({super.key});

  @override
  State<JsonImportPage> createState() => _JsonImportPageState();
}

class _JsonImportPageState extends State<JsonImportPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Student> _previewStudents = []; // Students parsed from JSON (preview)
  List<Student> _dbStudents = [];     // Students currently in SQLite
  bool _isLoading = false;
  String _status = 'No file loaded yet.';

  @override
  void initState() {
    super.initState();
    _loadDbStudents(); // Show what's already in the DB
  }

  /// Load students from SQLite to display current DB state.
  Future<void> _loadDbStudents() async {
    final students = await _dbHelper.getAllStudents();
    setState(() => _dbStudents = students);
  }

  /// READ JSON: Load and parse students.json from the assets folder.
  Future<void> _loadJsonFromAssets() async {
    setState(() {
      _isLoading = true;
      _status = 'Loading JSON file...';
    });

    try {
      // Read the JSON file bundled in assets/students.json
      final jsonString =
          await rootBundle.loadString('assets/students.json');
      final List<dynamic> jsonList = json.decode(jsonString);

      // Parse each JSON object into a Student model
      final students =
          jsonList.map((j) => Student.fromJson(j as Map<String, dynamic>)).toList();

      setState(() {
        _previewStudents = students;
        _status =
            'Loaded ${students.length} students from JSON. Tap "Import to SQLite" to save.';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _status = 'Error reading JSON: $e';
        _isLoading = false;
      });
    }
  }

  /// IMPORT: Batch-insert all JSON students into SQLite database.
  Future<void> _importToSQLite() async {
    if (_previewStudents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Load JSON first!')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _status = 'Importing to SQLite...';
    });

    try {
      // Use batch insert for efficiency – runs in a single transaction
      await _dbHelper.insertMultipleStudents(_previewStudents);
      await _loadDbStudents(); // Refresh DB view

      setState(() {
        _status =
            '✅ Imported ${_previewStudents.length} records into SQLite successfully!';
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Imported ${_previewStudents.length} students to SQLite!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _status = 'Error importing: $e';
        _isLoading = false;
      });
    }
  }

  /// Clear all records from SQLite (for demo/testing purposes).
  Future<void> _clearDatabase() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Records?'),
        content:
            const Text('This will delete ALL students from the SQLite database.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child:
                const Text('Clear All', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _dbHelper.deleteAllStudents();
      await _loadDbStudents();
      setState(() => _status = 'Database cleared.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('JSON Import → SQLite'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.indigo.shade200),
              ),
              child: Text(
                _status,
                style: TextStyle(color: Colors.indigo.shade800),
              ),
            ),

            const SizedBox(height: 16),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _loadJsonFromAssets,
                    icon: const Icon(Icons.file_open),
                    label: const Text('Load JSON File'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _importToSQLite,
                    icon: const Icon(Icons.save),
                    label: const Text('Import to SQLite'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Clear DB button
            OutlinedButton.icon(
              onPressed: _clearDatabase,
              icon: const Icon(Icons.delete_sweep, color: Colors.red),
              label: const Text('Clear SQLite Database',
                  style: TextStyle(color: Colors.red)),
            ),

            const SizedBox(height: 20),

            // Loading indicator
            if (_isLoading) const Center(child: CircularProgressIndicator()),

            // JSON Preview Section
            if (_previewStudents.isNotEmpty) ...[
              const Text(
                'JSON File Preview:',
                style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._previewStudents.map((s) => Card(
                    color: Colors.blue.shade50,
                    child: ListTile(
                      leading: const Icon(Icons.person_outline,
                          color: Colors.blue),
                      title: Text(s.name),
                      subtitle:
                          Text('Course: ${s.course}  |  Grade: ${s.grade}'),
                    ),
                  )),
              const SizedBox(height: 20),
            ],

            // Current SQLite DB State
            Text(
              'Current SQLite Database (${_dbStudents.length} records):',
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_dbStudents.isEmpty)
              const Text('No records in SQLite yet.',
                  style: TextStyle(color: Colors.grey))
            else
              ..._dbStudents.map((s) => Card(
                    color: Colors.green.shade50,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.green,
                        child: Text(
                          s.id.toString(),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(s.name),
                      subtitle: Text(
                          'Course: ${s.course}  |  Grade: ${s.grade}'),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}