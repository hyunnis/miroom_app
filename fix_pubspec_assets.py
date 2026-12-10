#!/usr/bin/env python3
# Fix empty asset items under `flutter: assets:` without touching other config.
from pathlib import Path
import datetime
import re
import shutil
import sys


def main() -> int:
    root = Path(__file__).resolve().parent
    pubspec = root / 'pubspec.yaml'
    if not pubspec.is_file():
        print('❌ pubspec.yaml 파일이 없습니다. 이 스크립트를 miroom_app 최상위 폴더에 넣어주세요.')
        return 2

    original = pubspec.read_text(encoding='utf-8')
    lines = original.splitlines(keepends=True)
    # Only inspect the root-level flutter: section and its direct assets: list.
    in_flutter = False
    in_assets = False
    deletions = []
    for index, line in enumerate(lines):
        s = line.rstrip('\r\n')
        if not s.strip() or s.lstrip().startswith('#'):
            continue
        leading = len(s) - len(s.lstrip(' '))
        if leading == 0:
            in_flutter = bool(re.match(r'^flutter:\s*(?:#.*)?$', s))
            in_assets = False
            continue
        if not in_flutter:
            continue
        if leading == 2:
            in_assets = bool(re.match(r'^  assets:\s*(?:#.*)?$', s))
            continue
        if not in_assets:
            continue
        # A direct asset item must be 4-spaces indented, e.g. `    - assets/images/`.
        # Bare '-' / explicit null cannot be accepted as asset paths.
        if leading == 4 and re.fullmatch(r'    -\s*(?:(?:null|~)\s*)?(?:#.*)?', s, flags=re.I):
            deletions.append(index)

    if not deletions:
        print('⚠️ flutter.assets에서 빈 항목을 찾지 못했습니다. 이 스크립트는 아무것도 수정하지 않았어요.')
        print('pubspec.yaml의 flutter: 아래 assets: 부분을 확인하거나 공유해주세요.')
        return 0

    backup = root / ('pubspec.yaml.before_asset_fix_' + datetime.datetime.now().strftime('%Y%m%d_%H%M%S'))
    shutil.copy2(pubspec, backup)
    new_lines = [line for i, line in enumerate(lines) if i not in set(deletions)]
    pubspec.write_text(''.join(new_lines), encoding='utf-8')
    print(f'✅ 잘못된 빈 asset 항목 {len(deletions)}개를 제거했습니다.')
    print('삭제된 원본 줄:', ', '.join(str(i+1) for i in deletions))
    print('백업 파일:', backup.name)
    print('기존 이미지 및 폰트 파일과 등록 경로는 변경하지 않았습니다.')
    print('이제 실행: flutter pub get')
    return 0

if __name__ == '__main__':
    sys.exit(main())
