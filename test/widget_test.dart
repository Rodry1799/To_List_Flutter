import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_list/models/task_model.dart';

void main() {
  test('Task copyWith preserves identity and updates status', () {
    final task = Task(
      title: 'مهمة أصلية',
      description: 'وصف',
      icon: Icons.task_alt,
      iconColor: Colors.blue,
      time: '10:00 AM',
    );

    final completed = task.copyWith(isCompleted: true, progress: 100.0);

    expect(completed.id, task.id);
    expect(completed.title, task.title);
    expect(completed.isCompleted, isTrue);
    expect(completed.effectiveProgress, 100);
  });
}
