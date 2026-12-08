import 'package:flutter/material.dart';

import 'repository.dart';
import 'screens/login_screen.dart';
import 'screens/todo_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await Repo.load();
  runApp(TodoTrainerApp(repo: repo));
}

class TodoTrainerApp extends StatelessWidget {
  const TodoTrainerApp({super.key, required this.repo});
  final Repo repo;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo Trainer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: ListenableBuilder(
        listenable: repo,
        builder: (_, __) =>
            repo.currentUser == null ? LoginScreen(repo: repo) : TodoScreen(repo: repo),
      ),
    );
  }
}