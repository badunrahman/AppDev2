import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
  runApp(const MyApp());
}


class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = kIsWeb
        ? 'student.db'
        : p.join(await getDatabasesPath(), 'student.db');

    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE students(id INTEGER PRIMARY KEY, fname TEXT, lname TEXT, marks INTEGER)',
        );
      },
    );
  }

  Future<void> insertStudent(Student student) async {
    final db = await database;
    await db.insert(
      'students',
      student.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Student>> getStudents() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('students');
    return List.generate(maps.length, (i) {
      return Student(
        id: maps[i]['id'],
        fname: maps[i]['fname'],
        lname: maps[i]['lname'],
        marks: maps[i]['marks'],
      );
    });
  }

  Future<void> updateStudent(Student student) async {
    final db = await database;
    await db.update(
      'students',
      student.toMap(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  Future<void> deleteStudent(int id) async {
    final db = await database;
    await db.delete(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}


// STUDENT MODEL


class Student {
  final int id;
  final String fname;
  final String lname;
  final int marks;

  Student({
    required this.id,
    required this.fname,
    required this.lname,
    required this.marks,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fname': fname,
      'lname': lname,
      'marks': marks,
    };
  }
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student CRUD',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),

      home: const RegisterScreen(),
    );
  }
}


class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _fnameController = TextEditingController();
  final _lnameController = TextEditingController();
  final _marksController = TextEditingController();
  final _idController = TextEditingController();
  final _dbHelper = DatabaseHelper();

  @override
  void dispose() {
    _fnameController.dispose();
    _lnameController.dispose();
    _marksController.dispose();
    _idController.dispose();
    super.dispose();
  }

  //  snackbar message
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }


  Future<void> _addStudent() async {
    // 1. Validate input
    if (_idController.text.isEmpty ||
        _fnameController.text.isEmpty ||
        _lnameController.text.isEmpty ||
        _marksController.text.isEmpty) {
      _showSnackBar('Please fill all fields');
      return;
    }

    // 2. Create the student object
    final newStudent = Student(
      id: int.parse(_idController.text),
      fname: _fnameController.text,
      lname: _lnameController.text,
      marks: int.parse(_marksController.text),
    );

    try {
      // 3. Insert into database
      await _dbHelper.insertStudent(newStudent);
      _showSnackBar('Student Registered Successfully!');


      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const StudentListScreen(),
          ),
        );
      }
    } catch (e) {
      _showSnackBar('Error registering student: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Application'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _fnameController,
              decoration: const InputDecoration(labelText: 'FName'),
            ),


            const SizedBox(height: 10),
            TextField(
              controller: _lnameController,
              decoration: const InputDecoration(labelText: 'LName'),
            ),


            const SizedBox(height: 10),

            TextField(
              controller: _marksController,
              decoration: const InputDecoration(labelText: 'Marks'),
              keyboardType: TextInputType.number,
            ),


            const SizedBox(height: 10),
            TextField(
              controller: _idController,
              decoration: const InputDecoration(labelText: 'ID'),
              keyboardType: TextInputType.number,
            ),


            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _addStudent,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),

              child: const Text('REGISTER'),
            ),

          ],
        ),
      ),
    );
  }
}


// SCREEN 2: STUDENT LIST


class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Student> _students = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshStudentList();
  }

  // Get all students from the DB and update the UI
  Future<void> _refreshStudentList() async {
    setState(() {
      _isLoading = true;
    });
    final data = await _dbHelper.getStudents();
    setState(() {
      _students = data;
      _isLoading = false;
    });
  }

  //  snackbar message
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // --- DELETE ---
  Future<void> _deleteStudent(int id) async {
    await _dbHelper.deleteStudent(id);
    await _refreshStudentList();
    _showSnackBar('Student Deleted Successfully!');
  }

  // --- UPDATE ---
  void _showUpdateForm(Student student) {

    final idController = TextEditingController(text: student.id.toString());
    final fnameController = TextEditingController(text: student.fname);
    final lnameController = TextEditingController(text: student.lname);
    final marksController = TextEditingController(text: student.marks.toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Student'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [


            TextField(
              controller: fnameController,
              decoration: const InputDecoration(labelText: 'FName'),
            ),

            TextField(
              controller: lnameController,
              decoration: const InputDecoration(labelText: 'LName'),
            ),


            TextField(
              controller: marksController,
              decoration: const InputDecoration(labelText: 'Marks'),
              keyboardType: TextInputType.number,
            ),


            TextField(
              controller: idController,
              decoration: const InputDecoration(labelText: 'ID'),
              keyboardType: TextInputType.number,
              enabled: false,
            ),


          ],
        ),


        actions: [

          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),


          ElevatedButton(
            child: const Text('Update'),
            onPressed: () async {



              final updatedStudent = Student(
                id: int.parse(idController.text),
                fname: fnameController.text,
                lname: lnameController.text,
                marks: int.parse(marksController.text),
              );


              await _dbHelper.updateStudent(updatedStudent);
              await _refreshStudentList();
              Navigator.of(context).pop();
              _showSnackBar('Student Updated Successfully!');


            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(


        title: const Text('My Application'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),


      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _students.isEmpty
          ? const Center(child: Text('No students found. Register one!'))
          : ListView.builder(


        itemCount: _students.length,
        itemBuilder: (context, index) {


          final student = _students[index];
          return Card(

            margin: const EdgeInsets.symmetric(

                vertical: 4, horizontal: 8),
            child: ListTile(

              title: Text('${student.fname} ${student.lname}'),
              subtitle:
              Text('Marks: ${student.marks}  |  ID: ${student.id}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(

                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _showUpdateForm(student),
                  ),
                  IconButton(


                    icon:


                    const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteStudent(student.id),
                  ),
                ],
              ),
            ),
          );
        },
      ),



      floatingActionButton: FloatingActionButton(
        onPressed: () {


          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const RegisterScreen(),
            ),
          );

        },


        child: const Icon(Icons.add),

      ),
    );
  }
}
