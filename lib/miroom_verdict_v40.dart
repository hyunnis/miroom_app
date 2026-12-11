import 'package:flutter/material.dart';
import 'models.dart';

/// 과제 판결은 안내 상태입니다. 실제 경험치는 개별 미션 완료에서만 지급합니다.
enum MiRoomVerdictKind { empty, notStarted, partial, completed }

class MiRoomVerdict {
  const MiRoomVerdict({
    required this.kind,
    required this.isOverdue,
    required this.completed,
    required this.total,
  });

  final MiRoomVerdictKind kind;
  final bool isOverdue;
  final int completed;
  final int total;
  int get remaining => total - completed;

  static MiRoomVerdict fromTask(StudyTask task, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final due = task.dueAt;
    final overdue = !task.isCompleted && due != null &&
        DateTime(due.year, due.month, due.day).isBefore(
          DateTime(today.year, today.month, today.day),
        );
    final count = task.missions.length;
    final done = task.completedCount;
    final kind = count == 0
        ? MiRoomVerdictKind.empty
        : done == count
            ? MiRoomVerdictKind.completed
            : done > 0
                ? MiRoomVerdictKind.partial
                : MiRoomVerdictKind.notStarted;
    return MiRoomVerdict(
      kind: kind, isOverdue: overdue, completed: done, total: count,
    );
  }

  String get title {
    switch (kind) {
      case MiRoomVerdictKind.empty:
        return '미션을 추가해 주세요';
      case MiRoomVerdictKind.notStarted:
        return isOverdue ? '마감 지남 · 다시 시작 판결' : '시작 전 · 준비 판결';
      case MiRoomVerdictKind.partial:
        return isOverdue ? '마감 지남 · 부분 완료 판결' : '부분 완료 · 실천 인정 판결';
      case MiRoomVerdictKind.completed:
        return '전체 완료 · 미션 성공 판결';
    }
  }

  String get description {
    switch (kind) {
      case MiRoomVerdictKind.empty:
        return '할 일을 작은 미션으로 등록하면 진행 상태를 확인할 수 있어요.';
      case MiRoomVerdictKind.notStarted:
        return isOverdue
            ? '실패가 아니에요. XP 차감 없이 날짜를 다시 정하거나 미션을 작게 나눠보세요.'
            : '아직 완료한 미션이 없어요. 작은 행동 하나부터 시작해봐요.';
      case MiRoomVerdictKind.partial:
        return isOverdue
            ? '${completed}/${total}개 완료! 이미 해낸 실천은 인정해요. 남은 ${remaining}개는 다시 계획해봐요.'
            : '${completed}/${total}개 완료! 남은 ${remaining}개도 내 속도대로 이어가면 돼요.';
      case MiRoomVerdictKind.completed:
        return '${total}개 미션을 모두 완료했어요! 완료한 미션에 대한 보상은 그대로 유지돼요.';
    }
  }
}

/// 기존 UI의 버튼/레이아웃을 변경하지 않는 과제 상세 판결 카드.
class MiRoomVerdictCard extends StatelessWidget {
  const MiRoomVerdictCard({super.key, required this.task});
  final StudyTask task;

  @override
  Widget build(BuildContext context) {
    final verdict = MiRoomVerdict.fromTask(task);
    final finished = verdict.kind == MiRoomVerdictKind.completed;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF2E9FA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE4D4F1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(finished ? Icons.verified_rounded : Icons.balance_rounded,
                size: 21, color: const Color(0xFF966CCB)),
            const SizedBox(width: 8),
            Expanded(child: Text(
              verdict.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800,
                  color: Color(0xFF4D2336)),
            )),
          ]),
          const SizedBox(height: 8),
          Text(verdict.description,
              style: const TextStyle(fontSize: 13, height: 1.45,
                  color: Color(0xFF685B74))),
          const SizedBox(height: 8),
          const Text('판결 기준: 미션 최초 완료 시 +30 XP · 자동 XP 차감 없음 · 전체 완료 추가 XP 없음',
              style: TextStyle(fontSize: 11, height: 1.45,
                  color: Color(0xFF82718F))),
        ],
      ),
    );
  }
}
