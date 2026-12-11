#!/usr/bin/env python3
"""MI+ROOM v38: patch only the profile-related parts of existing Flutter files.

Run from the project root after copying this script and profile_edit_screen.dart
into the root. All existing changed files are backed up before modification.
This script deliberately never edits pubspec.yaml.
"""
from __future__ import annotations

import re
import shutil
from pathlib import Path


def require(condition: bool, message: str) -> None:
    if not condition:
        raise SystemExit('❌ ' + message + '\n프로젝트 파일은 변경하지 않았어요.')


def main() -> None:
    project = Path.cwd()
    store_path = project / 'lib' / 'store.dart'
    home_path = project / 'lib' / 'screens' / 'home_screen.dart'
    target_profile = project / 'lib' / 'screens' / 'profile_edit_screen.dart'
    source_profile = Path(__file__).resolve().parent / 'profile_edit_screen.dart'
    require(store_path.is_file() and home_path.is_file(),
            'miroom_app 프로젝트 폴더에서 실행해 주세요 (lib/store.dart가 필요해요).')
    require(source_profile.is_file(), 'profile_edit_screen.dart를 스크립트와 같은 폴더에 넣어 주세요.')
    store = store_path.read_text(encoding='utf-8')
    home = home_path.read_text(encoding='utf-8')

    if 'String profileName =' not in store:
        anchor = "  String nickname = '아기판사';"
        require(anchor in store, 'store.dart의 닉네임 필드 구조가 예상과 달라요. 파일을 바꾸지 않고 중단합니다.')
        store = store.replace(anchor, anchor + "\n  String profileName = '';\n  String profilePhotoBase64 = '';", 1)

    if "profileName = data['profileName']" not in store:
        anchor = "    nickname = data['nickname'] as String? ?? '아기판사';"
        require(anchor in store, 'store.dart의 JSON 읽기 구조를 찾을 수 없어요.')
        store = store.replace(anchor, anchor +
            "\n    profileName = data['profileName'] as String? ?? '';"
            "\n    profilePhotoBase64 = data['profilePhotoBase64'] as String? ?? '';", 1)

    if "'profileName': profileName" not in store:
        anchor = "        'nickname': nickname,"
        require(anchor in store, 'store.dart의 JSON 저장 구조를 찾을 수 없어요.')
        store = store.replace(anchor, anchor +
            "\n        'profileName': profileName,"
            "\n        'profilePhotoBase64': profilePhotoBase64,", 1)

    if 'Future<void> updateProfile(' not in store:
        anchor = '  Future<void> setNotifications(bool enabled) async {'
        require(anchor in store, 'store.dart의 메서드 추가 위치를 찾지 못했어요.')
        method = '''  /// 이름/닉네임/사진만 수정합니다. 미션, XP, 판결 기록은 유지합니다.
  /// photoBase64가 null이면 기존 사진 유지, ''이면 사진 제거.
  Future<void> updateProfile({
    required String name,
    required String newNickname,
    String? photoBase64,
  }) async {
    final cleanedNickname = newNickname.trim();
    if (cleanedNickname.isEmpty) {
      throw ArgumentError('닉네임을 입력해 주세요.');
    }
    profileName = name.trim();
    nickname = cleanedNickname;
    if (photoBase64 != null) profilePhotoBase64 = photoBase64;
    await _save();
  }

'''
        store = store.replace(anchor, method + anchor, 1)

    if "import 'profile_edit_screen.dart';" not in home:
        anchor = "import 'task_screens.dart';"
        require(anchor in home, 'home_screen.dart의 import 추가 위치를 찾지 못했어요.')
        home = home.replace(anchor, anchor + "\nimport 'profile_edit_screen.dart';", 1)

    if 'ProfileEditScreen(store: store)' not in home:
        pattern = re.compile(r"(?m)^(?P<indent>\s*)ListTile\([^\n]*title:\s*const Text\('내 정보'\)[^\n]*\),$")
        match = pattern.search(home)
        require(match is not None, "home_screen.dart에서 설정 > '내 정보' 항목을 찾지 못했어요.")
        indent = match.group('indent')
        tile = """ListTile(
  contentPadding: EdgeInsets.zero,
  leading: MiRoomProfileAvatar(
    photoBase64: store.profilePhotoBase64,
    radius: 23,
  ),
  title: const Text('내 프로필'),
  subtitle: Text(store.profileName.trim().isNotEmpty
      ? '${store.profileName} · ${store.nickname}'
      : '${store.nickname} · ${store.email}'),
  trailing: const Icon(Icons.chevron_right_rounded),
  onTap: () => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ProfileEditScreen(store: store),
    ),
  ),
),"""
        home = home[:match.start()] + indent + tile.replace('\n', '\n' + indent) + home[match.end():]

    edits: dict[Path, str] = {}
    if store_path.read_text(encoding='utf-8') != store:
        edits[store_path] = store
    if home_path.read_text(encoding='utf-8') != home:
        edits[home_path] = home

    # The macOS sandbox must permit access to a user-selected image.
    entitlement_files = (
        project / 'macos/Runner/DebugProfile.entitlements',
        project / 'macos/Runner/Release.entitlements',
    )
    for path in entitlement_files:
        if not path.exists():
            continue
        xml = path.read_text(encoding='utf-8')
        if ('com.apple.security.files.user-selected.read-only' not in xml
                and 'com.apple.security.files.user-selected.read-write' not in xml):
            require('</dict>' in xml, f'{path}의 권한 설정 구조를 읽지 못했어요.')
            xml = xml.replace('</dict>',
                '  <key>com.apple.security.files.user-selected.read-only</key>\n'
                '  <true/>\n</dict>', 1)
            edits[path] = xml

    if target_profile.exists():
        require(target_profile.read_bytes() == source_profile.read_bytes(),
                '기존 profile_edit_screen.dart가 있어요. 임의로 덮어쓰지 않았어요. 먼저 백업해 주세요.')

    # Validate the final state before touching anything.
    require('Future<void> updateProfile(' in store
            and "'profileName': profileName" in store
            and 'ProfileEditScreen(store: store)' in home,
            '프로필 화면 연결 확인에 실패했어요.')

    for path, new_contents in edits.items():
        backup = path.with_name(path.name + '.before_profile_v38.bak')
        if not backup.exists():
            shutil.copy2(path, backup)
        path.write_text(new_contents, encoding='utf-8')

    if not target_profile.exists():
        shutil.copy2(source_profile, target_profile)

    print('✅ 내 프로필 화면 연결 완료!')
    print('✅ 이름/닉네임/프로필 사진 저장 코드 연결')
    print('✅ 기존 과제, XP, 기록 로직은 수정하지 않음')
    print('✅ 변경된 파일은 *.before_profile_v38.bak로 백업')
    print('')
    print('터미널에서 이어서 실행:')
    print('  flutter pub add file_selector')
    print('  flutter run -d macos')
    print('※ 이 스크립트는 pubspec.yaml을 수정하지 않았습니다.')


if __name__ == '__main__':
    main()
