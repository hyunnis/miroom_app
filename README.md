<div align="center">

<img src="assets/images/judge_base.png" width="180" alt="MI+ROOM 판사 고양이" />

# 🐱⚖️ MI+ROOM

### 미루던 일을, 작은 한 걸음부터.

**“오늘 다 못했어도 괜찮아요. 내일 다시 시작하면 돼요.”**

큰 과제를 작은 미션으로 나누고, 시작한 행동을 따뜻하게 인정해 주는  
**Flutter 기반 미션 실행 지원 앱**

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-macOS%20%7C%20Web-9D73DD?style=flat-square)
![Project](https://img.shields.io/badge/Project-App%20Programming%20(1)-E9DCF8?style=flat-square)

`작은 시작` · `미션 세분화` · `긍정적 판결` · `다시 시작하기`

</div>

---

## 🌷 01. 프로젝트 소개

**MI+ROOM(미룸)**은 해야 할 일을 알고 있어도 *무엇부터, 어떻게 시작해야 할지* 막막한 사용자를 위한 앱입니다.

과제를 한꺼번에 해결하도록 압박하는 대신, **작은 행동 하나를 선택하고 → 실행하고 → 완료를 인정받고 → 필요하면 다시 계획하는 경험**을 제공합니다.

| 항목 | 내용 |
| :-- | :-- |
| **프로젝트명** | MI+ROOM (미룸) |
| **개발 형태** | Flutter · Dart 기반 앱 프로그래밍 팀 프로젝트 |
| **주요 대상** | 과제 시작과 지속적인 실천에 어려움을 겪는 대학생·청년 (ADHD로 인한 실행기능의 어려움을 경험하는 사용자 포함) |
| **목표** | 행동 시작의 부담을 낮추고, 작은 실천을 지속할 수 있도록 지원 |
| **디자인 콘셉트** | 보라색 테마 · 판사 고양이 · 부담 없는 격려 메시지 |

> 💜 **MI+ROOM은 의료적 진단이나 치료를 제공하는 앱이 아닙니다.** 미션 분할, 집중 지원, 일정 재계획 등 일상적인 과제 수행을 돕는 UX를 지향합니다.

## ✨ 02. 핵심 기능

| 기능 | 설명 |
| :-- | :-- |
| 📝 **과제 등록·미션 세분화** | 과제를 작은 미션으로 나누고, 세부 단계를 추가·편집하며 진행 상황을 확인합니다. |
| ☝️ **지금 딱 하나만 시작하기** | 해야 할 일 목록 대신 현재 실행할 작은 행동 하나에 집중하도록 돕습니다. |
| ⏱️ **집중 지원** | 짧은 집중 시간을 설정하고, 현재 미션의 수행을 돕습니다. |
| ⚖️ **긍정적 판결** | 시작 전·부분 완료·전체 완료 등 진행 상태를 구분하고, 완료한 행동을 인정합니다. |
| 🌱 **경험치와 성장** | 완료한 부모 미션에 경험치를 지급하고, 레벨 및 고양이 판사 꾸미기에 연결합니다. |
| 📅 **내일로 이월·재계획** | 마감이 지난 과제를 재조정하고, 다음에 시작할 작은 행동을 제안합니다. |
| 💌 **다시 시작하기 응원** | 과제를 이월한 뒤 실패를 강조하는 대신 격려와 새로운 시작 날짜를 보여줍니다. |
| 📖 **판결 기록** | 완료한 미션의 판결과 활동 이력을 확인합니다. |
| 👤 **내 프로필** | 이름·닉네임·프로필 사진을 편집할 수 있도록 구성했습니다. |

### 🐾 서비스 흐름

```mermaid
flowchart LR
    A[과제 등록] --> B[작은 미션으로 나누기]
    B --> C[지금 딱 하나 시작하기]
    C --> D{완료했나요?}
    D -->|네| E[실천 인정 · XP]
    D -->|아직| F[다시 계획하기]
    E --> G[판결 기록 · 판사 성장]
    F --> C
```

### ⚖️ 경험치 설계

- **부모 미션 1개 완료 시 +30 XP**를 지급합니다.
- 하위 단계만 일부 완료한 경우에는 부모 미션 완료 보상을 지급하지 않습니다.
- 완료 체크를 해제했다가 다시 선택해도 같은 보상이 중복 누적되지 않도록 처리합니다.
- 미완료 상태 자체를 이유로 경험치를 차감하지 않습니다.

*경험치와 판결 기준은 개발 중 조정될 수 있으며, 실제 동작은 앱 실행 화면에서 최종 확인합니다.*

---

## 📚 03. 수업에서 배운 내용, MI+ROOM에 적용하기

> **App Programming (1) · L03~L11** 강의자료를 바탕으로 정리했습니다.  
> 아래의 ‘적용 내용’은 제공된 프로젝트 소스와 개발 과정에서 확인한 사례를 중심으로 작성했습니다. 강의에서 배웠다는 사실과 **실제로 사용한 위젯**을 구분했습니다.

| 강의 | 학습한 핵심 개념 | MI+ROOM 활용 사례 |
| :-- | :-- | :-- |
| **L03 · 위젯** | 위젯 트리, `Text`, `Image`, `Button`, 입력·상호작용 위젯 | 홈·미션·판결 화면을 여러 위젯을 조합해 구성했습니다. 완료 체크 UI는 **라디오 버튼처럼 보이는 선택 UI**이며, 실제 `Radio` 위젯 사용 여부와는 구분했습니다. |
| **L04 · Dart 기초** | 클래스, 인스턴스, 변수, 메서드 | `models.dart`에서 과제(`StudyTask`), 작은 미션(`SmallMission`), 판결 기록(`JudgmentRecord`)을 클래스로 정의하고 속성과 메서드를 사용했습니다. |
| **L05 · Flutter 기초** | `main.dart`, `MaterialApp`, Material Design 3, 프로젝트 구조 | `main.dart`를 앱 진입점으로 사용하고, `MaterialApp`과 공통 테마 파일(`theme.dart`)로 기본 화면 스타일을 관리했습니다. |
| **L06 · 레이아웃** | `Column`, `Row`, `Padding`, `Align`, `CircleAvatar` | 홈의 과제 카드와 미션 목록을 세로·가로 위젯으로 배치하고, 프로필·미션 번호에 원형 UI를 활용했습니다. |
| **L07 · 앱 UI와 기능 구현** | `AppBar`, 이미지 배치, 메서드를 통한 동작 연결 | 화면 상단 내비게이션과 고양이 캐릭터 이미지를 배치하고, 버튼을 눌렀을 때 과제 생성·완료 처리 메서드가 실행되도록 연결했습니다. |
| **L08 · Stateless / Stateful Widget** | `StatelessWidget`, `StatefulWidget`, `setState()` | 화면 역할에 따라 위젯을 분리하고, 과제 입력·미션 편집·타이머 등 변경되는 상태를 `StatefulWidget`과 `setState()`로 갱신했습니다. |
| **L09 · Button & Route** | `ElevatedButton`, `OutlinedButton`, `TextButton`, `Navigator` | 과제 등록·미션 추가·완료 버튼의 역할을 구분하고, `Navigator.push()`와 `MaterialPageRoute`로 상세 화면에 이동하도록 구현했습니다. |
| **L10 · 로그인 페이지와 리팩토링** | `TextField`, `SafeArea`, 입력창 스타일링, 코드 분리 | 로그인·회원가입·과제 등록 화면에 입력 위젯을 적용하고, 화면을 `screens/`로 분리하여 관리했습니다. |
| **L11 · 반응형 레이아웃** | 제약 조건, `MediaQuery`, `SingleChildScrollView` | 로그인 등 내용이 긴 화면에 `SingleChildScrollView`를 활용해 넘침을 줄였습니다. **반응형 브레이크포인트와 `MediaQuery`를 전 화면에 적용한 것은 별도 확인이 필요합니다.** |

<details>
<summary><b>🔎 수업 개념을 코드로 살펴보기</b></summary>

**① L04 — 클래스와 데이터 모델**

```dart
class SmallMission {
  final String id;
  String title;
  int minutes;
  bool done;
}
```

작은 미션의 **ID, 제목, 소요 시간, 완료 여부**를 하나의 데이터 모델로 관리하는 방식입니다. (구조를 이해하기 위한 축약 예시)

**② L08 — 상태 변경과 화면 갱신**

```dart
setState(() {
  dueAt = picked;
});
```

과제 등록 화면에서 날짜를 선택하면 상태를 변경하고 선택된 날짜를 화면에 반영합니다.

**③ L09 — 화면 이동**

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => TaskListScreen(store: store),
  ),
);
```

홈에서 과제 목록 화면으로 이동할 때 `Navigator`와 `MaterialPageRoute`를 사용합니다.

**④ L10 — 사용자 입력**

```dart
TextField(
  controller: title,
  decoration: const InputDecoration(
    hintText: '예: 전공 레포트 작성하기',
  ),
)
```

`TextField`를 통해 새 과제의 제목을 입력받습니다.

</details>

---

## 🛠️ 04. 사용 기술과 프로젝트 구조

| 기술 | 사용 목적 |
| :-- | :-- |
| **Flutter / Dart** | 화면 구성, 버튼 이벤트, 상태 변경과 화면 이동 |
| **Material Design 3** | 앱의 위젯 및 색상 테마 구성 |
| **`shared_preferences`** | 기기 내부에 과제·미션·판결 및 사용자 설정 저장 (확인된 MVP 소스 기준) |
| **PNG / GIF 리소스** | 로고, 판사 고양이, 꾸미기 아이템 및 시각적 피드백 |
| **Git / GitHub** | 소스 코드 버전 관리와 협업 |

<details>
<summary><b>📁 주요 Flutter 파일 보기</b></summary>

```text
miroom_app/
├── lib/
│   ├── main.dart                    # 앱 시작 및 초기 화면
│   ├── models.dart                  # 과제·미션·판결 데이터 모델
│   ├── store.dart                   # 상태 및 저장 로직
│   ├── theme.dart                   # 공통 디자인 테마
│   ├── widgets/                    # 공통 UI 요소
│   └── screens/
│       ├── auth_screens.dart        # 온보딩·로그인·회원가입
│       ├── home_screen.dart         # 홈·탭·설정
│       ├── task_screens.dart         # 과제·미션·집중·완료
│       ├── history_screen.dart      # 판결 기록
│       ├── growth_screens.dart      # 판사 성장·꾸미기
│       ├── one_step_screen.dart     # 하나만 시작하기 (추가 기능)
│       └── reschedule_encouragement_screen.dart
│                                    # 내일로 이월 응원 화면 (추가 기능)
├── assets/images/                  # 로고·캐릭터·아이템 이미지
└── pubspec.yaml                    # 패키지·에셋·폰트 등록
```

*프로필 편집 등 추가 화면의 파일 구성은 현재 로컬 프로젝트 버전에 따라 달라질 수 있습니다.*

</details>

## ▶️ 05. 실행 방법

Flutter SDK가 설치되어 있고, macOS 또는 웹 실행 환경이 준비되어 있어야 합니다.

```bash
flutter pub get
flutter analyze
flutter run -d macos
```

웹에서 실행하려면 아래 명령을 사용할 수 있습니다.

```bash
flutter run -d chrome
```

**참고:** 위 명령은 프로젝트 루트(`pubspec.yaml`이 있는 폴더)에서 실행합니다. 사용 중인 Flutter 버전과 플랫폼 설정에 따라 추가 설정이 필요할 수 있습니다.

---

## 🧩 06. 개발 과정에서 개선한 점

| 발견한 문제 | 개선 방향 |
| :-- | :-- |
| 큰 과제가 부담스럽고 시작하기 어려움 | 과제를 작은 미션으로 나누고 **한 번에 한 행동만** 보여주는 흐름 마련 |
| 미완료 과제가 쌓이면 다시 시작하기 부담스러움 | 날짜 이월·재계획 및 **비난하지 않는 격려 화면** 추가 |
| 완료한 행동의 기준이 불명확함 | 부분 완료·전체 완료 상태를 구분하고 XP 지급 기준 정리 |
| 미션을 반복 체크했을 때 경험치가 중복될 가능성 | 완료·취소 시 보상 상태를 점검하도록 로직 개선 |
| 여러 화면에서 UI가 달라지는 문제 | 공통 테마·컴포넌트 및 화면별 레이아웃 정리 |

### 🌱 앞으로 확인할 부분

- [ ] 사용자 테스트로 실제 과제 시작 부담이 줄어드는지 검증하기
- [ ] 마감 전 알림과 집중 지원 기능 고도화하기
- [ ] 다양한 화면 크기에서 레이아웃 테스트하기
- [ ] 로그인 인증 및 데이터 저장 방식 점검하기
- [ ] 주요 사용자 흐름을 자동 테스트로 보강하기

---

<div align="center">

### 🐾 오늘의 판결

**“완벽하게 끝내지 못해도, 시작했다는 사실은 남아요.”**

조금씩, 다시 시작하는 공간 **MI+ROOM** 💜

*App Programming (1) · Flutter Team Project*

</div>
