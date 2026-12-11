#!/usr/bin/env python3
"""MI+ROOM v40: 단일 설치 파일로 판결 안내와 XP 중복 지급 보호 적용.

- 프로젝트 최상위 폴더에서 실행
- store.dart, task_screens.dart만 필요한 부분을 수정 (다른 화면/데이터/YAML 변경 없음)
- 예상 구조가 아니면 어떠한 파일도 수정하지 않고 중단
- 재실행해도 중복으로 적용하지 않음
"""
from __future__ import annotations
import os
from pathlib import Path
import shutil
import sys

HERE = Path(__file__).resolve().parent
MARK = 'MIROOM_VERDICT_V40'

# Flutter에서 사용하는 판결 카드 코드를 설치 파일 안에 포함합니다.
VERDICT_DART = "import 'package:flutter/material.dart';\nimport 'models.dart';\n\n/// 과제 판결은 안내 상태입니다. 실제 경험치는 개별 미션 완료에서만 지급합니다.\nenum MiRoomVerdictKind { empty, notStarted, partial, completed }\n\nclass MiRoomVerdict {\n  const MiRoomVerdict({\n    required this.kind,\n    required this.isOverdue,\n    required this.completed,\n    required this.total,\n  });\n\n  final MiRoomVerdictKind kind;\n  final bool isOverdue;\n  final int completed;\n  final int total;\n  int get remaining => total - completed;\n\n  static MiRoomVerdict fromTask(StudyTask task, {DateTime? now}) {\n    final today = now ?? DateTime.now();\n    final due = task.dueAt;\n    final overdue = !task.isCompleted && due != null &&\n        DateTime(due.year, due.month, due.day).isBefore(\n          DateTime(today.year, today.month, today.day),\n        );\n    final count = task.missions.length;\n    final done = task.completedCount;\n    final kind = count == 0\n        ? MiRoomVerdictKind.empty\n        : done == count\n            ? MiRoomVerdictKind.completed\n            : done > 0\n                ? MiRoomVerdictKind.partial\n                : MiRoomVerdictKind.notStarted;\n    return MiRoomVerdict(\n      kind: kind, isOverdue: overdue, completed: done, total: count,\n    );\n  }\n\n  String get title {\n    switch (kind) {\n      case MiRoomVerdictKind.empty:\n        return '미션을 추가해 주세요';\n      case MiRoomVerdictKind.notStarted:\n        return isOverdue ? '마감 지남 · 다시 시작 판결' : '시작 전 · 준비 판결';\n      case MiRoomVerdictKind.partial:\n        return isOverdue ? '마감 지남 · 부분 완료 판결' : '부분 완료 · 실천 인정 판결';\n      case MiRoomVerdictKind.completed:\n        return '전체 완료 · 미션 성공 판결';\n    }\n  }\n\n  String get description {\n    switch (kind) {\n      case MiRoomVerdictKind.empty:\n        return '할 일을 작은 미션으로 등록하면 진행 상태를 확인할 수 있어요.';\n      case MiRoomVerdictKind.notStarted:\n        return isOverdue\n            ? '실패가 아니에요. XP 차감 없이 날짜를 다시 정하거나 미션을 작게 나눠보세요.'\n            : '아직 완료한 미션이 없어요. 작은 행동 하나부터 시작해봐요.';\n      case MiRoomVerdictKind.partial:\n        return isOverdue\n            ? '${completed}/${total}개 완료! 이미 해낸 실천은 인정해요. 남은 ${remaining}개는 다시 계획해봐요.'\n            : '${completed}/${total}개 완료! 남은 ${remaining}개도 내 속도대로 이어가면 돼요.';\n      case MiRoomVerdictKind.completed:\n        return '${total}개 미션을 모두 완료했어요! 완료한 미션에 대한 보상은 그대로 유지돼요.';\n    }\n  }\n}\n\n/// 기존 UI의 버튼/레이아웃을 변경하지 않는 과제 상세 판결 카드.\nclass MiRoomVerdictCard extends StatelessWidget {\n  const MiRoomVerdictCard({super.key, required this.task});\n  final StudyTask task;\n\n  @override\n  Widget build(BuildContext context) {\n    final verdict = MiRoomVerdict.fromTask(task);\n    final finished = verdict.kind == MiRoomVerdictKind.completed;\n    return Container(\n      width: double.infinity,\n      padding: const EdgeInsets.all(16),\n      decoration: BoxDecoration(\n        color: const Color(0xFFF2E9FA),\n        borderRadius: BorderRadius.circular(18),\n        border: Border.all(color: const Color(0xFFE4D4F1)),\n      ),\n      child: Column(\n        crossAxisAlignment: CrossAxisAlignment.start,\n        children: [\n          Row(children: [\n            Icon(finished ? Icons.verified_rounded : Icons.balance_rounded,\n                size: 21, color: const Color(0xFF966CCB)),\n            const SizedBox(width: 8),\n            Expanded(child: Text(\n              verdict.title,\n              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800,\n                  color: Color(0xFF4D2336)),\n            )),\n          ]),\n          const SizedBox(height: 8),\n          Text(verdict.description,\n              style: const TextStyle(fontSize: 13, height: 1.45,\n                  color: Color(0xFF685B74))),\n          const SizedBox(height: 8),\n          const Text('판결 기준: 미션 최초 완료 시 +30 XP · 자동 XP 차감 없음 · 전체 완료 추가 XP 없음',\n              style: TextStyle(fontSize: 11, height: 1.45,\n                  color: Color(0xFF82718F))),\n        ],\n      ),\n    );\n  }\n}\n"


def exactly_once(source: str, old: str, new: str, what: str) -> str:
    n = source.count(old)
    if n != 1:
        raise ValueError(f'{what}: 예상 위치를 찾지 못했어요 (일치 {n}개). 파일을 수정하지 않습니다.')
    return source.replace(old, new, 1)


def patch_store(s: str) -> str:
    if MARK+'_STORE' in s:
        return s
    # 판결 레코드 키도 유일하게 유지합니다.
    old = '''      mission.done = true;
      totalXp += 30;
      final key = _missionKey(taskId, missionId);
      _creditedMissionKeys.add(key);
      records.insert(0, JudgmentRecord('''
    newer = '''      mission.done = true;
      final key = _missionKey(taskId, missionId);
      // MIROOM_VERDICT_V40_STORE: 동일 미션의 XP는 한번만 적립
      final newlyCredited = _creditedMissionKeys.add(key);
      if (newlyCredited) totalXp += 30;
      records.removeWhere((record) => record.id == 'mission:$key');
      records.insert(0, JudgmentRecord('''
    old2 = '''    mission.done = true;
    totalXp += 30;
    final key = _missionKey(taskId, missionId);
    _creditedMissionKeys.add(key);
    records.insert(0, JudgmentRecord('''
    new2 = '''    mission.done = true;
    final key = _missionKey(taskId, missionId);
    // MIROOM_VERDICT_V40_STORE: 동일 미션의 XP는 한번만 적립
    final newlyCredited = _creditedMissionKeys.add(key);
    if (newlyCredited) totalXp += 30;
    records.removeWhere((record) => record.id == 'mission:$key');
    records.insert(0, JudgmentRecord('''
    # v39 코드에는 이미 creditedMissionKeys.add(key) 조건이 들어가 있으므로
    # 그 경우 store.dart는 그대로 둡니다.
    if old in s and old2 in s:
        s = exactly_once(s, old, newer, '작은 단계 XP 지급 코드')
        s = exactly_once(s, old2, new2, '일반 미션 XP 지급 코드')
    elif ("if (_creditedMissionKeys.add(key)) totalXp += miRoomMissionXp;" in s
          and "records.removeWhere((record) => record.id == 'mission:$key');" in s):
        return s
    else:
        raise ValueError('기존 store.dart의 완료·XP 지급 코드가 예상 버전과 달라요. 작업 중단.')
    return s


def patch_tasks(s: str) -> str:
    if MARK+'_TASKS' in s:
        return s
    imp = "import '../miroom_verdict_v40.dart';"
    s = exactly_once(s, "import 'package:flutter/material.dart';",
                     "import 'package:flutter/material.dart';\n" + imp,
                     'task_screens.dart import')
    anchor = '        if (!task.isCompleted) ...[\n'
    insertion = '''        // MIROOM_VERDICT_V40_TASKS: 판결은 과제 진행 상황을 설명하는 카드입니다.
        const SizedBox(height: 14),
        MiRoomVerdictCard(task: task),
'''
    s = exactly_once(s, anchor, insertion + anchor, '과제 상세 판결 카드')
    # 기존 완료 판결은 새 카드와 중복되어 제거. 실패해도 위험 없게 optional.
    old_completed = "        if (task.isCompleted) const MiCard(color: MiColors.lavenderSoft, child: Text('🎉 모든 미션을 완료했어요! 멋진 판결입니다.')),\n"
    s = s.replace(old_completed, '', 1)
    return s


def main() -> int:
    project = Path.cwd().resolve()
    store = project/'lib/store.dart'
    task_screen = project/'lib/screens/task_screens.dart'
    verdict_target = project/'lib/miroom_verdict_v40.dart'
    for p in (store, task_screen):
        if not p.is_file():
            print(f'❌ 필요한 파일 없음: {p}')
            return 1
    try:
        original_store = store.read_text(encoding='utf-8')
        original_task = task_screen.read_text(encoding='utf-8')
        planned_store = patch_store(original_store)
        planned_task = patch_tasks(original_task)
        verdict_bytes = VERDICT_DART.encode('utf-8')
        if verdict_target.exists() and verdict_target.read_bytes() != verdict_bytes:
            raise ValueError('기존 lib/miroom_verdict_v40.dart가 다릅니다. 덮어쓰지 않고 중단합니다.')
        if planned_task.count("import '../miroom_verdict_v40.dart';") != 1 or planned_task.count('MiRoomVerdictCard(task: task)') != 1:
            raise ValueError('화면 연결 검증 실패')
        # 저장 동작은 변경하지 않습니다. 기존 미션 기록 및 XP JSON 구조 보존.
        for field in ("'totalXp': totalXp", "'creditedMissionKeys': _creditedMissionKeys.toList()", "'records': records.map"):
            if field not in planned_store:
                raise ValueError(f'저장 항목을 확인할 수 없음: {field}')
    except Exception as exc:
        print(f'❌ {exc}\n원래 파일은 그대로 두었어요.')
        return 1

    changes = [(store, original_store, planned_store), (task_screen, original_task, planned_task)]
    touched = []
    for path, before, after in changes:
        if before == after:
            continue
        backup = path.with_name(path.name + '.before_verdict_v40.bak')
        if not backup.exists():
            shutil.copy2(path, backup)
        path.write_text(after, encoding='utf-8')
        touched.append(str(path.relative_to(project)))
    if not verdict_target.exists():
        verdict_target.write_bytes(verdict_bytes)
        touched.append(str(verdict_target.relative_to(project)))
    print('✅판결 기준 및 XP 중복 지급 방지 연결 완료')
    print('수정/추가:', ', '.join(touched) if touched else '이미 적용되어 변경 없음')
    print('기존 파일 백업: *.before_verdict_v40.bak')
    print('과제/판결/XP 저장 데이터는 초기화하지 않았습니다.')
    print('다음 명령어: flutter analyze && flutter run -d macos')
    return 0


if __name__ == '__main__':
    sys.exit(main())
