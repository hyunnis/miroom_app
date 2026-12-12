#!/usr/bin/env python3
# coding: ascii
"""MI+ROOM v44: open an encouragement screen after moving a task to tomorrow.
Only patches two UI Dart files and creates one new screen.
No pubspec.yaml, store, mission, XP or persisted data modifications.
"""
from datetime import datetime
from pathlib import Path
import shutil
import sys

MARK = 'MIROOM_RESCHEDULE_ENCOURAGEMENT_V44'
DART_CONTENT = "import 'package:flutter/material.dart';\nimport '../models.dart';\nimport '../store.dart';\nimport 'task_screens.dart';\n\n/// Shows encouragement only after a new due date has been saved successfully.\n/// This screen does not change tasks, XP, or verdict records.\nclass RescheduleEncouragementScreen extends StatelessWidget {\n  const RescheduleEncouragementScreen({\n    super.key,\n    required this.store,\n    required this.task,\n    required this.newDueDate,\n    this.openDetailOnPlan = false,\n  });\n\n  final MiRoomStore store;\n  final StudyTask task;\n  final DateTime newDueDate;\n  final bool openDetailOnPlan;\n\n  static const _purple = Color(0xFF9D73DD);\n  static const _plum = Color(0xFF4D263C);\n  static const _muted = Color(0xFF80718E);\n\n  String get _nextSmallAction {\n    for (final mission in task.missions) {\n      if (mission.done) continue;\n      for (final step in mission.substeps) {\n        if (!step.done) return step.title;\n      }\n      return mission.title;\n    }\n    return '\uac00\uc7a5 \uc26c\uc6b4 \ud589\ub3d9\ubd80\ud130 5\ubd84\ub9cc \uc2dc\uc791\ud558\uae30';\n  }\n\n  void _openPlan(BuildContext context) {\n    if (!openDetailOnPlan) {\n      Navigator.of(context).pop();\n      return;\n    }\n    Navigator.of(context).pushReplacement<void, void>(\n      MaterialPageRoute<void>(\n        builder: (_) => TaskDetailScreen(store: store, taskId: task.id),\n      ),\n    );\n  }\n\n  @override\n  Widget build(BuildContext context) {\n    final newDate = '${newDueDate.month}\uc6d4 ${newDueDate.day}\uc77c';\n    return Scaffold(\n      backgroundColor: const Color(0xFFFAF8FF),\n      appBar: AppBar(\n        title: const Text('\ub2e4\uc2dc \uc2dc\uc791\ud558\uae30'),\n        centerTitle: true,\n        backgroundColor: const Color(0xFFFAF8FF),\n        elevation: 0,\n      ),\n      body: SafeArea(\n        child: Center(\n          child: ConstrainedBox(\n            constraints: const BoxConstraints(maxWidth: 440),\n            child: ListView(\n              padding: const EdgeInsets.fromLTRB(24, 10, 24, 26),\n              children: [\n                Center(\n                  child: Container(\n                    width: 164,\n                    height: 164,\n                    alignment: Alignment.center,\n                    decoration: const BoxDecoration(\n                      color: Color(0xFFF1E8FB),\n                      shape: BoxShape.circle,\n                    ),\n                    child: Image.asset(\n                      'assets/images/judge_base.png',\n                      width: 148,\n                      height: 148,\n                      fit: BoxFit.contain,\n                      errorBuilder: (_, __, ___) => const Icon(\n                        Icons.pets_rounded, size: 72, color: _purple,\n                      ),\n                    ),\n                  ),\n                ),\n                const SizedBox(height: 19),\n                const Text(\n                  '\uad1c\ucc2e\uc544\uc694,\\n\ub0b4\uc77c \ub2e4\uc2dc \uc2dc\uc791\ud558\uba74 \ub3fc\uc694.',\n                  textAlign: TextAlign.center,\n                  style: TextStyle(\n                    fontSize: 25,\n                    height: 1.35,\n                    fontWeight: FontWeight.w900,\n                    color: _plum,\n                  ),\n                ),\n                const SizedBox(height: 12),\n                const Text(\n                  '\uc624\ub298 \ub2e4 \ub9c8\uce58\uc9c0 \ubabb\ud588\ub2e4\uace0 \ud574\uc11c\\n\uadf8\ub3d9\uc548\uc758 \ub178\ub825\uc774 \uc0ac\ub77c\uc9c0\ub294 \uac74 \uc544\ub2c8\uc5d0\uc694.\\n\ub0b4\uc77c\uc740 \uc791\uc740 \ud55c \uac78\uc74c\ubd80\ud130 \uc2dc\uc791\ud574\ubd10\uc694. \U0001f49c',\n                  textAlign: TextAlign.center,\n                  style: TextStyle(fontSize: 13, height: 1.65, color: _muted),\n                ),\n                const SizedBox(height: 26),\n                Container(\n                  padding: const EdgeInsets.all(19),\n                  decoration: BoxDecoration(\n                    color: Colors.white,\n                    borderRadius: BorderRadius.circular(20),\n                    border: Border.all(color: const Color(0xFFE9DDF6)),\n                  ),\n                  child: Column(\n                    crossAxisAlignment: CrossAxisAlignment.start,\n                    children: [\n                      const Row(children: [\n                        Icon(Icons.event_available_rounded, color: _purple, size: 19),\n                        SizedBox(width: 7),\n                        Text('\uc0c8\ub85c\uc6b4 \uc2dc\uc791 \ub0a0\uc9dc', style: TextStyle(\n                          color: _purple, fontWeight: FontWeight.w800, fontSize: 13,\n                        )),\n                      ]),\n                      const SizedBox(height: 7),\n                      Text('$newDate\ub85c \uc77c\uc815\uc744 \uc62e\uacbc\uc5b4\uc694', style: const TextStyle(\n                        fontSize: 19, fontWeight: FontWeight.w900, color: _plum,\n                      )),\n                      const SizedBox(height: 7),\n                      Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis,\n                        style: const TextStyle(fontSize: 13, color: _muted)),\n                      const Divider(height: 26, color: Color(0xFFEEE6F5)),\n                      const Text('\ub0b4\uc77c\uc758 \uccab \ubc88\uc9f8 \uc791\uc740 \ud589\ub3d9', style: TextStyle(\n                        fontSize: 12, fontWeight: FontWeight.w800, color: _purple,\n                      )),\n                      const SizedBox(height: 7),\n                      Text(_nextSmallAction, style: const TextStyle(\n                        fontSize: 17, height: 1.4,\n                        fontWeight: FontWeight.w800, color: _plum,\n                      )),\n                    ],\n                  ),\n                ),\n                const SizedBox(height: 15),\n                const Text(\n                  '\uc644\ub8cc\ud55c \ubbf8\uc158\uacfc \uacbd\ud5d8\uce58\ub294 \uadf8\ub300\ub85c \uc720\uc9c0\ub3fc\uc694.',\n                  textAlign: TextAlign.center,\n                  style: TextStyle(fontSize: 12, color: _muted),\n                ),\n                const SizedBox(height: 24),\n                SizedBox(\n                  height: 52,\n                  child: FilledButton(\n                    onPressed: () => Navigator.of(context).pop(),\n                    style: FilledButton.styleFrom(\n                      backgroundColor: _purple,\n                      foregroundColor: Colors.white,\n                      shape: RoundedRectangleBorder(\n                        borderRadius: BorderRadius.circular(16),\n                      ),\n                    ),\n                    child: const Text('\uc88b\uc544\uc694, \ub0b4\uc77c \ub2e4\uc2dc \uc2dc\uc791\ud560\uac8c\uc694',\n                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),\n                  ),\n                ),\n                const SizedBox(height: 6),\n                TextButton(\n                  onPressed: () => _openPlan(context),\n                  child: const Text('\ub0a8\uc740 \ubbf8\uc158 \uc0b4\ud3b4\ubcf4\uae30',\n                    style: TextStyle(color: _plum, fontWeight: FontWeight.w700)),\n                ),\n              ],\n            ),\n          ),\n        ),\n      ),\n    );\n  }\n}\n"
HOME_REPLACEMENT = "  // MIROOM_RESCHEDULE_ENCOURAGEMENT_V44: show feedback after a successful save.\n  Future<void> _moveOverdueToTomorrow(StudyTask task) async {\n    final now = DateTime.now();\n    final tomorrow = DateTime(now.year, now.month, now.day)\n        .add(const Duration(days: 1));\n    final updated = await store.rescheduleTask(task.id, tomorrow);\n    if (!mounted) return;\n    if (!updated) {\n      ScaffoldMessenger.of(context).showSnackBar(\n        const SnackBar(content: Text('\uc77c\uc815\uc744 \ubcc0\uacbd\ud558\uc9c0 \ubabb\ud588\uc5b4\uc694. \ub2e4\uc2dc \uc2dc\ub3c4\ud574 \uc8fc\uc138\uc694.')),\n      );\n      return;\n    }\n    ScaffoldMessenger.of(context).hideCurrentSnackBar();\n    await Navigator.of(context).push<void>(\n      MaterialPageRoute<void>(\n        builder: (_) => RescheduleEncouragementScreen(\n          store: store,\n          task: task,\n          newDueDate: tomorrow,\n          openDetailOnPlan: true,\n        ),\n      ),\n    );\n  }\n"
DETAIL_INSERTION = '    // MIROOM_RESCHEDULE_ENCOURAGEMENT_V44: only for the tomorrow shortcut.\n    if (ok && tomorrow) {\n      ScaffoldMessenger.of(context).hideCurrentSnackBar();\n      await Navigator.of(context).push<void>(\n        MaterialPageRoute<void>(\n          builder: (_) => RescheduleEncouragementScreen(\n            store: store,\n            task: task,\n            newDueDate: picked,\n          ),\n        ),\n      );\n      return;\n    }'


def insert_import(src: str, new_import: str, anchor: str) -> str:
    if new_import in src:
        return src
    if src.count(anchor) != 1:
        raise ValueError('Expected Dart import not found exactly once: ' + anchor)
    return src.replace(anchor, anchor + '\n' + new_import, 1)


def patch_home(src: str) -> str:
    imp = "import 'reschedule_encouragement_screen.dart';"
    if MARK in src:
        if imp not in src or 'RescheduleEncouragementScreen(' not in src:
            raise ValueError('Home screen looks partially installed; no changes made')
        return src
    start = '  Future<void> _moveOverdueToTomorrow(StudyTask task) async {'
    finish = '\n  @override\n  Widget build(BuildContext context) {'
    if src.count(start) != 1:
        raise ValueError('Home postpone method not found exactly once')
    left = src.index(start)
    right = src.find(finish, left)
    if right < 0:
        raise ValueError('Home postpone method end not found')
    old = src[left:right]
    if 'store.rescheduleTask(task.id, tomorrow)' not in old or 'ScaffoldMessenger.of(context)' not in old:
        raise ValueError('Home postpone method differs from the expected version')
    src = src[:left] + HOME_REPLACEMENT + src[right:]
    return insert_import(src, imp, "import 'task_screens.dart';")


def patch_tasks(src: str) -> str:
    imp = "import 'reschedule_encouragement_screen.dart';"
    if MARK in src:
        if imp not in src or 'RescheduleEncouragementScreen(' not in src:
            raise ValueError('Task detail looks partially installed; no changes made')
        return src
    start = '  Future<void> _pickDate(BuildContext context, StudyTask task, {bool tomorrow = false}) async {'
    finish = '\n  List<String> _suggestSmallSteps(String title) {'
    if src.count(start) != 1:
        raise ValueError('Task detail date method not found exactly once')
    left = src.index(start)
    right = src.find(finish, left)
    if right < 0:
        raise ValueError('Task detail date method end not found')
    old = src[left:right]
    anchor = '    if (!context.mounted) return;'
    if old.count(anchor) != 1 or 'store.rescheduleTask(task.id, picked)' not in old:
        raise ValueError('Task detail date method differs from expected version')
    new = old.replace(anchor, anchor + '\n' + DETAIL_INSERTION, 1)
    src = src[:left] + new + src[right:]
    return insert_import(src, imp, "import '../widgets/ui.dart';")


def main() -> int:
    root = Path.cwd().resolve()
    home = root / 'lib/screens/home_screen.dart'
    tasks = root / 'lib/screens/task_screens.dart'
    screen = root / 'lib/screens/reschedule_encouragement_screen.dart'
    if not home.is_file() or not tasks.is_file() or not (root / 'lib/store.dart').is_file():
        print('ERROR: run this from the miroom_app project directory.')
        return 1
    try:
        original_home = home.read_text(encoding='utf-8')
        original_tasks = tasks.read_text(encoding='utf-8')
        result_home = patch_home(original_home)
        result_tasks = patch_tasks(original_tasks)
        if (result_home == original_home) != (result_tasks == original_tasks):
            raise ValueError('One screen is already patched and the other is not. Aborting safely.')
        if screen.is_file() and screen.read_text(encoding='utf-8') != DART_CONTENT:
            raise ValueError('A different reschedule_encouragement_screen.dart already exists.')
        if screen.exists() and not screen.is_file():
            raise ValueError('Screen path exists but is not a file.')
        if result_home == original_home and result_tasks == original_tasks and screen.is_file():
            print('OK: v44 is already installed. No files changed.')
            return 0
        if 'RescheduleEncouragementScreen(' not in result_home:
            raise ValueError('Home route verification failed.')
        if 'RescheduleEncouragementScreen(' not in result_tasks:
            raise ValueError('Detail route verification failed.')
    except Exception as exc:
        print('ERROR: ' + str(exc))
        print('No files were changed.')
        return 1

    stamp = datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    backup = root.parent / 'miroom_backups' / ('v44_' + stamp)
    created_screen = False
    try:
        backup.mkdir(parents=True, exist_ok=False)
        shutil.copy2(home, backup / home.name)
        shutil.copy2(tasks, backup / tasks.name)
        home.write_text(result_home, encoding='utf-8')
        tasks.write_text(result_tasks, encoding='utf-8')
        if not screen.is_file():
            screen.write_text(DART_CONTENT, encoding='utf-8')
            created_screen = True
    except Exception as exc:
        try:
            home.write_text(original_home, encoding='utf-8')
            tasks.write_text(original_tasks, encoding='utf-8')
            if created_screen:
                screen.unlink()
        except OSError:
            pass
        print('ERROR while writing files: ' + str(exc))
        print('Original source backups: ' + str(backup))
        return 1

    print('OK: v44 encouragement screen is installed.')
    print('Patched: lib/screens/home_screen.dart, lib/screens/task_screens.dart')
    print('Created: lib/screens/reschedule_encouragement_screen.dart')
    print('Backups (outside Git project): ' + str(backup))
    print('No pubspec.yaml, store, mission, XP, or saved user data changed.')
    print('Next: flutter analyze && flutter run -d macos')
    return 0


if __name__ == '__main__':
    sys.exit(main())
