# MI+ROOM — Flutter 기능형 프로토타입

사용자가 제공한 MI+ROOM 메인 화면과 팀 발표자료를 참고해 만든 **시연용 Flutter MVP**입니다.

## 실행하기 (Mac / VS Code)

Flutter SDK 설치 및 PATH 설정이 완료되었다는 전제입니다.

1. 이 ZIP의 `mi_room_flutter` 폴더를 원하는 위치에 압축 해제합니다.
2. VS Code에서 해당 폴더를 엽니다.
3. VS Code 터미널에서 다음 명령을 순서대로 입력합니다.

```bash
flutter doctor
flutter create --project-name mi_room .
flutter pub get
flutter run
```

`flutter create`는 현재 폴더에 Android/iOS/Web 등 실행에 필요한 Flutter 플랫폼 프로젝트 파일을 채웁니다. 같은 이름의 파일을 덮어쓸지 묻는다면 `lib/`, `pubspec.yaml`, `assets/`의 제공된 소스는 유지하세요. 기존 생성된 Flutter 앱이 있다면, 제공된 `lib/`, `assets/`, `pubspec.yaml`을 프로젝트로 복사한 뒤 `flutter pub get`만 실행해도 됩니다.

장치가 여러 개이면 `flutter devices`로 확인한 후 `flutter run -d <device-id>`를 사용할 수 있습니다.

## 포함된 기능

- 3장 온보딩과 데모 로그인/회원가입/프로필/일일 목표 설정
- 제공된 UI 시안의 고양이 판사 이미지를 사용한 홈
- 새 과제 등록, 마감일 선택, 작은 미션 추가·편집·순서 변경
- 미션별 집중 타이머 (시작, 일시정지, 완료)
- 완료 후 긍정적 판결, 경험치 +30, 레벨 진행률
- 판결 기록 목록/상세, 최근 7일 완료량
- 내 판사 성장 상태, 일부 아이템 선택/해금 시연
- 알림 설정 상태, 하루 목표, 로그아웃
- `shared_preferences`를 이용한 기기 내부 과제/미션/판결 데이터 저장

## 중요한 구현 범위

- **실제 로그인/회원가입 아님:** 이메일은 데모 식별용이고 비밀번호는 저장하지 않으며 서버에서 검증하지 않습니다. 실서비스에서는 Firebase Authentication 또는 자체 인증 서버를 연동하세요.
- **데이터 보관:** 이 데모는 한 기기에 하나의 로컬 데이터 집합만 저장하며, 사용자별 데이터 분리/동기화/백업이 없습니다.
- **알림:** 설정값만 저장합니다. 푸시 알림이나 로컬 예약 알림은 구현되지 않았습니다.
- **타이머:** 미션 화면이 열려 있는 동안만 작동합니다. 백그라운드 실행/복구 기능은 다음 단계에서 필요합니다.
- **꾸미기:** 캐릭터 에셋을 실제로 교체하는 대신 아이콘 오버레이로 표현했습니다.
- **개발 환경:** 여기에는 Flutter SDK가 없어 `flutter analyze`나 실기기 빌드는 직접 실행하지 못했습니다. 코드 파일과 리소스가 포함된 스타터 프로젝트로 제공됩니다.

## 프로젝트 구조

```text
mi_room_flutter/
  lib/
    main.dart                  앱 진입점, 상태별 초기 화면
    models.dart                과제/미션/판결 모델
    store.dart                 상태 관리, 기기 내부 저장
    theme.dart                 컬러, 폼 스타일
    widgets/ui.dart            공통 버튼/카드/텍스트
    screens/auth_screens.dart  온보딩, 로그인, 회원가입
    screens/home_screen.dart   홈, 탭 메뉴, 설정
    screens/task_screens.dart  과제 등록, 미션 편집, 타이머, 판결
    screens/growth_screens.dart 캐릭터 성장/꾸미기
    screens/history_screen.dart 기록 목록/상세
  assets/images/judge_hero.png  기존 홈 시안에서 잘라 사용한 캐릭터 영역
  pubspec.yaml
```

## 다음 작업 제안

1. 실제 Figma의 색상/폰트/여백 수치로 UI 조정
2. 고양이 판사의 투명 배경 PNG 또는 Blender 렌더 이미지를 받아 캐릭터 컴포넌트 교체
3. 실제 계정 기능과 기기 간 데이터 동기화
4. 미션 생성 추천, 레벨업 애니메이션, 알림, 타이머 백그라운드 대응
