import 'package:flutter/material.dart';
import 'database_helper.dart';

// Here we are using a global variable. You can use something like
// get_it in a production app.
final dbHelper = DatabaseHelper();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? startupError;
  try {
    await dbHelper.init();
  } catch (e, st) {
    startupError = e.toString();
    debugPrint('Database init failed: $e');
    debugPrint(st.toString());
  }
  runApp(MyApp(startupError: startupError));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.startupError});

  final String? startupError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'lite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: startupError == null
          ? const MyHomePage()
          : StartupErrorScreen(message: startupError!),
    );
  }
}

class StartupErrorScreen extends StatelessWidget {
  const StartupErrorScreen({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Startup Error')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.redAccent),
              borderRadius: BorderRadius.circular(12),
              color: Colors.red.shade50,
            ),
            child: Text(
              'Database failed to initialize:\n\n$message',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _idController = TextEditingController(text: '1');
  String _status = 'Ready';

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  void _setStatus(String message) {
    if (!mounted) return;
    setState(() => _status = message);
  }

  ButtonStyle get _buttonStyle => ElevatedButton.styleFrom(
    minimumSize: const Size(double.infinity, 44),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    padding: const EdgeInsets.symmetric(vertical: 12),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('lite')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.teal.shade200),
                borderRadius: BorderRadius.circular(14),
                color: Colors.teal.shade50,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextField(
                    controller: _idController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Record ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _insert,
                    style: _buttonStyle,
                    child: const Text('Insert'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _query,
                    style: _buttonStyle,
                    child: const Text('Query All'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _queryById,
                    style: _buttonStyle,
                    child: const Text('Query by ID'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _update,
                    style: _buttonStyle,
                    child: const Text('Update'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _delete,
                    style: _buttonStyle,
                    child: const Text('Delete by ID'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _deleteAll,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 44),
                      side: const BorderSide(color: Colors.redAccent),
                    ),
                    child: const Text('Delete All'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _status,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Button onPressed methods

  int? _currentId() {
    return int.tryParse(_idController.text.trim());
  }

  Future<void> _insert() async {
    // row to insert
    final row = <String, dynamic>{
      DatabaseHelper.columnName: 'Bob',
      DatabaseHelper.columnAge: 23,
    };
    final id = await dbHelper.insert(row);
    debugPrint('inserted row id: $id');
    _setStatus('Inserted row id: $id');
  }

  Future<void> _query() async {
    final allRows = await dbHelper.queryAllRows();
    debugPrint('query all rows:');
    for (final row in allRows) {
      debugPrint(row.toString());
    }
    _setStatus('Queried ${allRows.length} row(s). See debug console.');
  }

  Future<void> _queryById() async {
    final id = _currentId();
    if (id == null) {
      _setStatus('Enter a valid numeric ID.');
      return;
    }
    final rows = await dbHelper.queryById(id);
    if (rows.isEmpty) {
      _setStatus('No record found for ID $id.');
      debugPrint('query by id: no row for id $id');
      return;
    }
    debugPrint('query by id ($id): ${rows.first}');
    _setStatus('Found record for ID $id. See debug console.');
  }

  Future<void> _update() async {
    final id = _currentId() ?? 1;
    // row to update
    final row = <String, dynamic>{
      DatabaseHelper.columnId: id,
      DatabaseHelper.columnName: 'Mary',
      DatabaseHelper.columnAge: 32,
    };
    final rowsAffected = await dbHelper.update(row);
    debugPrint('updated $rowsAffected row(s)');
    _setStatus('Updated $rowsAffected row(s) for ID $id.');
  }

  Future<void> _delete() async {
    final id = _currentId();
    if (id == null) {
      _setStatus('Enter a valid numeric ID.');
      return;
    }
    final rowsDeleted = await dbHelper.delete(id);
    debugPrint('deleted $rowsDeleted row(s): row $id');
    _setStatus('Deleted $rowsDeleted row(s) for ID $id.');
  }

  Future<void> _deleteAll() async {
    final rowsDeleted = await dbHelper.deleteAll();
    debugPrint('deleted all rows: $rowsDeleted');
    _setStatus('Deleted all rows ($rowsDeleted).');
  }
}
