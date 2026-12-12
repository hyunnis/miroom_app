import 'package:flutter/material.dart';
import '../models.dart';
import '../store.dart';
import 'task_screens.dart';

/// Shows encouragement only after a new due date has been saved successfully.
/// This screen does not change tasks, XP, or verdict records.
class RescheduleEncouragementScreen extends StatelessWidget {
  const RescheduleEncouragementScreen({
    super.key,
    required this.store,
    required this.task,
    required this.newDueDate,
    this.openDetailOnPlan = false,
  });

  final MiRoomStore store;
  final StudyTask task;
  final DateTime newDueDate;
  final bool openDetailOnPlan;

  static const _purple = Color(0xFF9D73DD);
  static const _plum = Color(0xFF4D263C);
  static const _muted = Color(0xFF80718E);

  String get _nextSmallAction {
    for (final mission in task.missions) {
      if (mission.done) continue;
      for (final step in mission.substeps) {
        if (!step.done) return step.title;
      }
      return mission.title;
    }
    return '가장 쉬운 행동부터 5분만 시작하기';
  }

  void _openPlan(BuildContext context) {
    if (!openDetailOnPlan) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => TaskDetailScreen(store: store, taskId: task.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final newDate = '${newDueDate.month}월 ${newDueDate.day}일';
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      appBar: AppBar(
        title: const Text('다시 시작하기'),
        centerTitle: true,
        backgroundColor: const Color(0xFFFAF8FF),
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 26),
              children: [
                Center(
                  child: Container(
                    width: 194,
                    height: 194,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF1E8FB),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      'assets/images/reschedule_cat.png',
                      width: 186,
                      height: 186,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.pets_rounded, size: 72, color: _purple,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  '괜찮아요,\n내일 다시 시작하면 돼요.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 25,
                    height: 1.35,
                    fontWeight: FontWeight.w900,
                    color: _plum,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '오늘 다 마치지 못했다고 해서\n그동안의 노력이 사라지는 건 아니에요.\n내일은 작은 한 걸음부터 시작해봐요. 💜',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, height: 1.65, color: _muted),
                ),
                const SizedBox(height: 26),
                Container(
                  padding: const EdgeInsets.all(19),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE9DDF6)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(children: [
                        Icon(Icons.event_available_rounded, color: _purple, size: 19),
                        SizedBox(width: 7),
                        Text('새로운 시작 날짜', style: TextStyle(
                          color: _purple, fontWeight: FontWeight.w800, fontSize: 13,
                        )),
                      ]),
                      const SizedBox(height: 7),
                      Text('$newDate로 일정을 옮겼어요', style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w900, color: _plum,
                      )),
                      const SizedBox(height: 7),
                      Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, color: _muted)),
                      const Divider(height: 26, color: Color(0xFFEEE6F5)),
                      const Text('내일의 첫 번째 작은 행동', style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w800, color: _purple,
                      )),
                      const SizedBox(height: 7),
                      Text(_nextSmallAction, style: const TextStyle(
                        fontSize: 17, height: 1.4,
                        fontWeight: FontWeight.w800, color: _plum,
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  '완료한 미션과 경험치는 그대로 유지돼요.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: _muted),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: _purple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('좋아요, 내일 다시 시작할게요',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => _openPlan(context),
                  child: const Text('남은 미션 살펴보기',
                    style: TextStyle(color: _plum, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
