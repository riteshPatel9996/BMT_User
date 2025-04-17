import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/add_task_model.dart';

final addTaskProvider = StateProvider<AddTaskModel>((ref) => AddTaskModel());
