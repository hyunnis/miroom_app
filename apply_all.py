#!/usr/bin/env python3
"""MI+ROOM 피드백 통합 v39 - 현재 코드를 최대한 보존하는 선택적, 검증형 패치.

외부 패키지 추가 없음. 변경 예상 위치가 다르면 수정하지 않고 종료.
"""
from __future__ import annotations
import difflib
import re
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
TAG = 'MIROOM_V39'


def replace_once(src: str, old: str, new: str, label: str) -> str:
    count = src.count(old)
    if count != 1:
        raise ValueError(f'{label} 위치를 찾지 못했어요 (일치 {count}회). 기존 코드를 유지합니다.')
    return src.replace(old, new, 1)


def insert_once(src: str, token: str, code: str, label: str) -> str:
    return replace_once(src, token, code + token, label)


def patch_store(src: str) -> str:
    if 'MIROOM_V39_STORE_BEGIN' in src:
        return src
    src = replace_once(src, "import 'dart:convert';", "import 'dart:convert';\nimport 'package:flutter/services.dart';\nimport 'miroom_feedback_v39.dart';", 'store import')
    src = replace_once(src, '  bool _didMigrateLegacySplit = false;',
        '  bool _didMigrateLegacySplit = false;\n'
        '  /// 일정 변경 이력. 기존 미션/판결/XP와 분리해 저장합니다.\n'
        '  final List<Map<String, dynamic>> replanHistory = [];', 'replan field')
    src = replace_once(src, '    return store;\n  }',
        '    await store._syncRemindersV39();\n    return store;\n  }', 'load reminder sync')
    src = replace_once(src, "    costume = data['costume'] as String? ?? '기본 법복';",
        "    costume = data['costume'] as String? ?? '기본 법복';\n"
        "    replanHistory.clear();\n"
        "    final oldPlans = data['replanHistory'];\n"
        "    if (oldPlans is List) {\n"
        "      replanHistory.addAll(oldPlans.whereType<Map>()\n"
        "          .map((entry) => Map<String, dynamic>.from(entry)));\n"
        "    }", 'replan restore')
    src = replace_once(src, "        'costume': costume,",
        "        'costume': costume,\n        'replanHistory': replanHistory,", 'replan save')
    # Versioned native notification bridge; does not require pubspec.yaml edits.
    store_method = '''  // MIROOM_V39_STORE_BEGIN
  /// macOS에서 앱을 닫아도 발송될 수 있도록 로컬 알림을 운영체제에 예약합니다.
  /// 다른 플랫폼은 기존 기능에 영향이 없으며, 알림은 macOS에서만 지원합니다.
  Future<void> _syncRemindersV39() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.macOS) return;
    try {
      await const MethodChannel('miroom/reminders_v39').invokeMethod<bool>(
        'sync',
        <String, dynamic>{
          'enabled': notifications && signedIn,
          'tasks': <Map<String, dynamic>>[
            for (final task in tasks)
              if (!task.isCompleted && task.dueAt != null)
                <String, dynamic>{
                  'id': task.id,
                  'title': task.title,
                  'dueMs': task.dueAt!.millisecondsSinceEpoch,
                },
          ],
        },
      );
    } on MissingPluginException {
      debugPrint('MI+ROOM: macOS 알림 채널 미등록 (웹/테스트 빌드에서는 정상).');
    } catch (error) {
      debugPrint('MI+ROOM: 알림 예약 실패: $error');
    }
  }
  // MIROOM_V39_STORE_END

'''
    src = insert_once(src, '  Future<void> finishOnboarding() async {', store_method, 'store reminders method')
    src = replace_once(src,
      "      debugPrint('MI+ROOM local data could not be saved: $error');\n    }\n  }\n",
      "      debugPrint('MI+ROOM local data could not be saved: $error');\n    }\n"
      "    await _syncRemindersV39();\n  }\n", 'save reminder trigger')
    src = replace_once(src,
      "    tasks[index].dueAt = DateTime(date.year, date.month, date.day);\n    await _save();",
      "    final previous = tasks[index].dueAt;\n"
      "    tasks[index].dueAt = DateTime(date.year, date.month, date.day);\n"
      "    replanHistory.insert(0, <String, dynamic>{\n"
      "      'taskId': taskId,\n"
      "      'previousDue': previous?.toIso8601String(),\n"
      "      'newDue': tasks[index].dueAt!.toIso8601String(),\n"
      "      'changedAt': DateTime.now().toIso8601String(),\n"
      "    });\n"
      "    if (replanHistory.length > 100) replanHistory.removeRange(100, replanHistory.length);\n"
      "    await _save();", 'reschedule history')
    # Award once only, and replace the record to avoid duplicates on previous invalid state.
    before = """      mission.done = true;
      totalXp += 30;
      final key = _missionKey(taskId, missionId);
      _creditedMissionKeys.add(key);
      records.insert(0, JudgmentRecord("""
    after = """      mission.done = true;
      final key = _missionKey(taskId, missionId);
      if (_creditedMissionKeys.add(key)) totalXp += miRoomMissionXp;
      records.removeWhere((record) => record.id == 'mission:$key');
      records.insert(0, JudgmentRecord("""
    src = replace_once(src,before,after,'substep XP one-time')
    before = """    mission.done = true;
    totalXp += 30;
    final key = _missionKey(taskId, missionId);
    _creditedMissionKeys.add(key);
    records.insert(0, JudgmentRecord("""
    after = """    mission.done = true;
    final key = _missionKey(taskId, missionId);
    if (_creditedMissionKeys.add(key)) totalXp += miRoomMissionXp;
    records.removeWhere((record) => record.id == 'mission:$key');
    records.insert(0, JudgmentRecord("""
    src = replace_once(src,before,after,'normal XP one-time')
    return src


def patch_home(src: str) -> str:
    if 'MIROOM_V39_HOME_BEGIN' in src:
        return src
    src = replace_once(src, "import 'package:flutter/material.dart';",
        "import 'package:flutter/material.dart';\nimport 'package:flutter/foundation.dart';\nimport 'package:flutter/services.dart';\nimport '../miroom_feedback_v39.dart';",
        'home import')
    src = src.replace("설정 상태만 저장됩니다 (실제 푸시 알림 미구현)",
        "macOS에서 마감 전날 18시·당일 9시에 알림 (권한 필요)")
    # Preserve current settings style; an in-place test tile confirms macOS permission.
    test_anchor = "          const Divider(),\n          ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.flag_outlined)"
    test_tile = '''          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.notifications_active_outlined, color: MiColors.lavender),
            title: const Text('알림 테스트'),
            subtitle: const Text('macOS에서 5초 후 테스트 알림 보내기'),
            onTap: () async {
              if (kIsWeb || defaultTargetPlatform != TargetPlatform.macOS) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('알림 테스트는 macOS 앱에서 지원해요.')),
                );
                return;
              }
              bool ok = false;
              try {
                ok = await const MethodChannel('miroom/reminders_v39')
                    .invokeMethod<bool>('test') ?? false;
              } catch (_) {
                ok = false;
              }
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
                ok ? '5초 후 테스트 알림이 도착해요.'
                   : '알림 권한 또는 macOS 알림 설정을 확인해 주세요.',
              )));
            },
          ),
          const Divider(),
'''
    src = insert_once(src, test_anchor, test_tile, 'settings notification test')
    # Keep the existing Settings layout and v38 profile entry unchanged.
    anchor = "        const SizedBox(height: 18),\n        MiCard(child: ListTile(\n          contentPadding: EdgeInsets.zero,\n          leading: const Icon(Icons.restart_alt_rounded"
    share_card = '''        // MIROOM_V39_HOME_BEGIN: 외부 계정 없이 통계 텍스트만 복사/공유.
        const SizedBox(height: 14),
        MiCard(child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.ios_share_outlined, color: MiColors.lavender),
          title: const Text('나의 작은 실천 공유하기'),
          subtitle: const Text('과제 이름·개인정보 없이 달성 수치만 복사'),
          trailing: const Icon(Icons.copy_rounded),
          onTap: () async {
            final summary = miRoomShareSummary(
              totalTasks: store.tasks.length,
              completedTasks: store.tasks.where((task) => task.isCompleted).length,
              completedMissions: store.doneMissionCount,
              level: store.level,
            );
            await Clipboard.setData(ClipboardData(text: summary));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('달성 요약을 복사했어요. 친구에게 붙여넣어 공유해보세요!')),
            );
          },
        )),
        // MIROOM_V39_HOME_END
'''
    src = insert_once(src, anchor, share_card, 'settings share row')
    return src


def patch_tasks(src: str) -> str:
    if 'MIROOM_V39_TASKS_BEGIN' in src:
        return src
    src = replace_once(src,"import 'package:flutter/material.dart';",
        "import 'package:flutter/material.dart';\nimport '../miroom_feedback_v39.dart';",
        'task import')
    # Do not change UI layout; append status info in existing details without new cards.
    anchor = "        if (task.isCompleted) const MiCard(color: MiColors.lavenderSoft, child: Text('🎉 모든 미션을 완료했어요! 멋진 판결입니다.'))," 
    updated = """        // MIROOM_V39_TASKS_BEGIN: 부분/미완료/완료 상태를 동일한 기존 디자인에 표시.
        if (!task.isCompleted) Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(miRoomProgressLabel(task),
            style: const TextStyle(color: MiColors.muted, fontSize: 12)),
        ),
        // MIROOM_V39_TASKS_END
"""
    src = insert_once(src, anchor, updated, 'task status annotation')
    return src


def patch_swift(src: str, swift_code: str) -> str:
    if 'MIROOM_V39_NATIVE_NOTIFICATIONS_BEGIN' in src:
        return src
    if 'import UserNotifications' not in src:
        src = replace_once(src, 'import FlutterMacOS', 'import FlutterMacOS\nimport UserNotifications', 'macOS import')
    registration = re.compile(r'(?m)^(?P<indent>\s*)RegisterGeneratedPlugins\(registry: flutterViewController\)$')
    matches = list(registration.finditer(src))
    if len(matches) != 1:
        raise ValueError(f'macOS registration 위치를 찾지 못했어요 (일치 {len(matches)}회)')
    match = matches[0]
    indent = match.group('indent')
    src = (src[:match.end()] + '\n' + indent +
           'MiRoomLocalNotificationsV39.configure(viewController: flutterViewController)' +
           src[match.end():])
    return src.rstrip() + '\n\n' + swift_code.rstrip() + '\n'


def main() -> int:
    root = Path.cwd()
    required = {
        'lib/store.dart': patch_store,
        'lib/screens/home_screen.dart': patch_home,
        'lib/screens/task_screens.dart': patch_tasks,
        'macos/Runner/MainFlutterWindow.swift': lambda s: patch_swift(s, (HERE/'mac_notification_swift.txt').read_text(encoding='utf-8')),
    }
    if not all((root / x).is_file() for x in required):
        print('❌ miroom_app 프로젝트의 최상위 폴더에서 실행해 주세요. 누락된 파일:')
        for name in required:
            if not (root/name).is_file(): print('  -',name)
        return 1
    target_helper = root/'lib/miroom_feedback_v39.dart'
    helper_contents = (HERE/'miroom_feedback_v39.dart').read_text(encoding='utf-8')
    if target_helper.exists() and target_helper.read_text(encoding='utf-8') != helper_contents:
        print('❌ 동일한 이름의 별도 기능 파일이 이미 있어요. 덮어쓰지 않습니다.')
        return 1

    # Compute every change in memory first; any incompatibility => zero writes.
    edits = {}
    try:
        for name, processor in required.items():
            path = root/name
            original = path.read_text(encoding='utf-8')
            updated = processor(original)
            if updated != original:
                edits[path] = updated
    except ValueError as err:
        print('❌ 버전 호환성 검사 실패:',err)
        print('  어떤 파일도 변경하지 않았어요. 현재 파일을 보내주면 맞춰줄 수 있어요.')
        return 1

    # A previously installed helper is acceptable and remains unchanged.
    for path, updated in edits.items():
        backup = path.with_name(path.name + '.before_v39.bak')
        if not backup.exists():
            shutil.copy2(path, backup)
        path.write_text(updated, encoding='utf-8')
    if not target_helper.exists():
        target_helper.write_text(helper_contents,encoding='utf-8')
    # Unit tests are copied only if they do not exist yet.
    src_test = HERE/'miroom_feedback_v39_test.dart'
    target_test = root/'test/miroom_feedback_v39_test.dart'
    target_test.parent.mkdir(parents=True, exist_ok=True)
    if not target_test.exists(): shutil.copy2(src_test, target_test)
    print('✅ MI+ROOM v39 적용 완료. 기존 화면 구성과 리소스 파일은 유지했습니다.')
    print('✅ 변경 파일 백업: *.before_v39.bak')
    print('✅ XP 중복방지 + 판결 상태 + 일정 변경 이력 + macOS 로컬 알림 + 공유용 요약 복사')
    print('🚨 macOS 알림은 최초 권한 허용이 필요합니다. Chrome에서는 알림을 예약하지 않습니다.')
    print('▶ flutter analyze')
    print('▶ flutter test test/miroom_feedback_v39_test.dart')
    print('▶ flutter run -d macos')
    return 0

if __name__ == '__main__':
    sys.exit(main())
