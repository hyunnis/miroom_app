#!/usr/bin/env python3
"""MI+ROOM: set native macOS Flutter window content size to 402 x 874 points.
Run in the Flutter project root (folder containing `macos/` and `lib/`).
Works both on the original Swift file and on a file patched by v31.
"""
from pathlib import Path
import re
import shutil
import sys

WIDTH = 402
HEIGHT = 874

swift_file = Path.cwd() / 'macos' / 'Runner' / 'MainFlutterWindow.swift'
if not swift_file.is_file():
    sys.exit('오류: macos/Runner/MainFlutterWindow.swift가 없어요. miroom_app 폴더에서 실행해 주세요.')

original = swift_file.read_text(encoding='utf-8')

def patch_block(indent):
    return '\n'.join([
        indent + '// MIROOM_WINDOW_SIZE_BEGIN',
        indent + '// MI+ROOM macOS initial window content size (logical points).',
        indent + 'DispatchQueue.main.async { [weak self] in',
        indent + '  guard let window = self else { return }',
        indent + f'  window.setContentSize(NSSize(width: {WIDTH}, height: {HEIGHT}))',
        indent + '  window.center()',
        indent + '  // To lock the window size, uncomment the next line:',
        indent + '  // window.styleMask.remove(.resizable)',
        indent + '}',
        indent + '// MIROOM_WINDOW_SIZE_END',
    ])

start = '// MIROOM_WINDOW_SIZE_BEGIN'
end = '// MIROOM_WINDOW_SIZE_END'
if start in original or end in original:
    # Update the v31 block, even when the previous patch has already been applied.
    pat = re.compile(r'(?m)^(?P<indent>[ \t]*)// MIROOM_WINDOW_SIZE_BEGIN[ \t]*\n.*?^[ \t]*// MIROOM_WINDOW_SIZE_END[ \t]*$', re.S | re.M)
    matches = list(pat.finditer(original))
    if len(matches) != 1 or original.count(start) != 1 or original.count(end) != 1:
        sys.exit('안전 중단: 이전 크기 설정 구간이 예상과 달라요. 파일을 수정하지 않았어요.')
    match = matches[0]
    updated = original[:match.start()] + patch_block(match.group('indent')) + original[match.end():]
else:
    pat = re.compile(r'(?m)^(?P<indent>[ \t]*)super\.awakeFromNib\(\)[ \t]*$')
    matches = list(pat.finditer(original))
    if len(matches) != 1:
        sys.exit('안전 중단: super.awakeFromNib() 위치를 찾지 못했어요. 파일을 수정하지 않았어요.')
    match = matches[0]
    updated = original[:match.start()] + match.group(0) + '\n' + patch_block(match.group('indent')) + original[match.end():]

if updated == original:
    print('이미 402 x 874 크기로 설정되어 있어요. 변경할 필요가 없어요.')
    sys.exit(0)

# Keep a copy of the exact Swift file immediately before this run.
backup = swift_file.with_name('MainFlutterWindow.before_v32.swift.bak')
num = 2
while backup.exists():
    backup = swift_file.with_name(f'MainFlutterWindow.before_v32_{num}.swift.bak')
    num += 1
shutil.copy2(swift_file, backup)
swift_file.write_text(updated, encoding='utf-8')
print('완료! macOS 창 콘텐츠 시작 크기: 402 x 874 포인트')
print('기존 Swift 백업:', backup)
print('앱을 종료한 다음 `flutter run -d macos`로 다시 실행해 주세요.')
