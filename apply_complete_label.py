#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MI+ROOM v42: 모든 미션을 완료하면 '전체 완료'로 표시.

v41 프로젝트에 적용하는 단일 파일 패치입니다.
과제/미션/XP 저장 로직은 건드리지 않습니다.
일치하지 않는 소스 구조에는 아무것도 덮어쓰지 않고 종료합니다.
"""
from __future__ import annotations
from datetime import datetime
from pathlib import Path
import shutil
import sys

MARK = 'MIROOM_COMPLETE_LABEL_V42'


def replace_once(src: str, before: str, after: str, label: str) -> str:
    n = src.count(before)
    if n != 1:
        raise ValueError(f'{label}: 예상 코드 {n}개 발견(정확히 1개 필요). 수정 중단.')
    return src.replace(before, after, 1)


def patch_tasks(src: str) -> str:
    if MARK in src:
        return src
    if 'MiRoomVerdictCard(task: task)' not in src:
        raise ValueError('v41 판결 카드가 없습니다. v41 적용 상태를 확인해 주세요.')
    src = replace_once(
        src,
        "const Text('완료!', style: TextStyle(",
        "const Text('전체 완료', style: TextStyle(",
        '과제 목록 완료 배지',
    )
    src = replace_once(
        src,
        "_filterChip(MiRoomTaskFilter.completed, '완료', completed),",
        "_filterChip(MiRoomTaskFilter.completed, '전체 완료', completed),",
        '과제 목록 필터명',
    )
    # 미션을 완료한 직후 보이는 '오늘의 판결' 화면에 부모 과제 완료 여부 전달.
    src = replace_once(
        src,
        '          missionTitle: widget.selection.mission.title,\n',
        '          missionTitle: widget.selection.mission.title,\n'
        '          isTaskComplete: widget.selection.task.isCompleted,\n',
        '집중 미션 완료 화면',
    )
    src = replace_once(
        src,
        '        missionTitle: selection.mission.title,\n',
        '        missionTitle: selection.mission.title,\n'
        '        isTaskComplete: selection.task.isCompleted,\n',
        '작은 단계 완료 화면',
    )
    src = replace_once(
        src,
        '  const VerdictScreen({super.key, required this.store, required this.missionTitle, this.promotedFrom});\n'
        '  final MiRoomStore store;\n'
        '  final String missionTitle;\n'
        '  final String? promotedFrom;',
        '  const VerdictScreen({super.key, required this.store, required this.missionTitle, this.promotedFrom, this.isTaskComplete = false});\n'
        '  final MiRoomStore store;\n'
        '  final String missionTitle;\n'
        '  final String? promotedFrom;\n'
        '  final bool isTaskComplete;',
        '판결 화면 인자',
    )
    src = replace_once(
        src,
        "const Text('미션 성공!', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: MiColors.plum)),",
        "Text(isTaskComplete ? '전체 완료! 🎉' : '미션 성공!',\n"
        "        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: MiColors.plum)),",
        '판결 화면 제목',
    )
    src = replace_once(
        src,
        "const Text('한 단계를 실제로 마쳤다는 것만으로 충분히 멋져요!\\n오늘의 판결은 긍정적 실천 판결입니다. ⚖️', textAlign: TextAlign.center, style: TextStyle(color: MiColors.muted, height: 1.6)),",
        "Text(isTaskComplete\n"
        "        ? '과제의 모든 미션을 완료했어요!\\n오늘의 판결은 전체 완료 · 미션 성공 판결입니다. ⚖️'\n"
        "        : '한 단계를 실제로 마쳤다는 것만으로 충분히 멋져요!\\n오늘의 판결은 긍정적 실천 판결입니다. ⚖️',\n"
        "        textAlign: TextAlign.center, style: const TextStyle(color: MiColors.muted, height: 1.6)),",
        '판결 화면 설명',
    )
    # 상세 화면에서 '작은 단계' 마지막 체크 후 보이는 팝업.
    src = replace_once(
        src,
        '        context, missionTitle: mission.title,\n'
        '        promotedFrom: previousRank != store.judgeTitle ? previousRank : null,',
        '        context, missionTitle: mission.title,\n'
        '        isTaskComplete: task.isCompleted,\n'
        '        promotedFrom: previousRank != store.judgeTitle ? previousRank : null,',
        '상세 미션 완료 팝업',
    )
    # 홈에서 직접 완료했을 때도 같은 팝업을 재사용할 수 있게 옵션 추가.
    src = replace_once(
        src,
        '  required String missionTitle,\n'
        '  String? promotedFrom,\n'
        '  String? promotedTo,\n'
        '}) async {',
        '  required String missionTitle,\n'
        '  bool isTaskComplete = false,\n'
        '  String? promotedFrom,\n'
        '  String? promotedTo,\n'
        '}) async {',
        '축하 팝업 인자',
    )
    src = replace_once(
        src,
        "title: const Text('⚖️ 미션 성공!', textAlign: TextAlign.center),",
        "title: Text(isTaskComplete ? '🎉 전체 완료!' : '⚖️ 미션 성공!', textAlign: TextAlign.center),",
        '축하 팝업 제목',
    )
    src = replace_once(
        src,
        'Future<void> showMiRoomMissionSuccessDialog(',
        f'// {MARK}: 화면 표시만 변경합니다. XP·판결 데이터는 변경하지 않습니다.\n'
        'Future<void> showMiRoomMissionSuccessDialog(',
        '적용 표시',
    )
    return src


def patch_home(src: str) -> str:
    if MARK in src:
        return src
    src = replace_once(
        src,
        '        missionTitle: mission.title,\n'
        '        promotedFrom: previousRank != store.judgeTitle ? previousRank : null,',
        '        missionTitle: mission.title,\n'
        '        isTaskComplete: selection.task.isCompleted,\n'
        '        promotedFrom: previousRank != store.judgeTitle ? previousRank : null,',
        '홈 미션 완료 팝업',
    )
    return src.replace(
        '        isTaskComplete: selection.task.isCompleted,',
        f'        // {MARK}: 모든 미션을 마쳤는지 화면으로 전달\n'
        '        isTaskComplete: selection.task.isCompleted,', 1,
    )


def main() -> int:
    root = Path.cwd().resolve()
    targets = [
        (root / 'lib/screens/task_screens.dart', patch_tasks),
        (root / 'lib/screens/home_screen.dart', patch_home),
    ]
    if not (root / 'lib/miroom_verdict_v40.dart').is_file():
        print('❌ v41 판결 기능 파일이 없어요: lib/miroom_verdict_v40.dart')
        return 1
    for path, _ in targets:
        if not path.is_file():
            print(f'❌ 파일을 찾을 수 없어요: {path}')
            return 1
    changes = []
    try:
        for path, patch in targets:
            original = path.read_text(encoding='utf-8')
            updated = patch(original)
            if updated != original:
                changes.append((path, original, updated))
        if changes and len(changes) != len(targets):
            raise ValueError('두 화면 중 하나만 적용된 상태입니다. 추가 수정 없이 중단합니다.')
    except Exception as exc:
        print(f'❌ 현재 코드와 맞지 않아 적용을 중단했어요: {exc}')
        print('기존 코드와 저장 데이터는 변경하지 않았어요.')
        return 1

    if not changes:
        print('✅ v42가 이미 적용되어 있어요. 다시 수정하지 않았습니다.')
        return 0

    # 소스 백업은 Git 프로젝트 바깥의 폴더에 보관합니다.
    stamp = datetime.now().strftime('%Y%m%d_%H%M%S')
    backup_dir = root.parent / 'miroom_backups' / f'v42_{stamp}'
    try:
        backup_dir.mkdir(parents=True, exist_ok=False)
        for path, original, _ in changes:
            shutil.copy2(path, backup_dir / path.name)
        for path, _, updated in changes:
            path.write_text(updated, encoding='utf-8')
    except Exception as exc:
        # 쓰기 단계에서 예외가 난 경우도 기존 내용을 되돌립니다.
        for path, original, _ in changes:
            try:
                path.write_text(original, encoding='utf-8')
            except OSError:
                pass
        print(f'❌ 파일 저장 실패: {exc}')
        return 1

    print('✅ MI+ROOM v42 전체 완료 라벨 연결 성공!')
    print('변경 파일: lib/screens/task_screens.dart, lib/screens/home_screen.dart')
    print(f'원본 백업 위치(프로젝트 밖): {backup_dir}')
    print('XP·미션·판결·사용자 데이터는 변경하지 않았어요.')
    print('확인: flutter analyze && flutter run -d macos')
    return 0


if __name__ == '__main__':
    sys.exit(main())
