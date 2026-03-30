import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/task/task_bloc.dart';
import 'bloc/task/task_event.dart';
import 'bloc/draft/draft_bloc.dart';
import 'bloc/filter/filter_bloc.dart';
import 'core/theme.dart';
import 'data/repositories/task_repository.dart';
import 'presentation/screens/task_list_screen.dart';

void main() {
  runApp(const TaskManagerApp());
}

class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = TaskRepository();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => TaskBloc(repository)..add(LoadTasks()),
        ),
        BlocProvider(create: (_) => DraftBloc()),
        BlocProvider(create: (_) => FilterBloc()),
      ],
      child: MaterialApp(
        title: 'Task Manager',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system, // phone ke system theme follow karega
        home: const TaskListScreen(),
      ),
    );
  }
}