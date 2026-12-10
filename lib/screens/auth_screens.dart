import 'package:flutter/material.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/ui.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.store, this.onFinished});
  final MiRoomStore store;
  // When provided, let the root entry flow close onboarding without
  // resetting the user's saved login state or task history.
  final VoidCallback? onFinished;
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  int current = 0;
  final pages = const [
    (
      '해야 할 일은 많은데,\n시작이 막막한가요?',
      '작은 시작이 어려웠던 하루도 괜찮아요.',
      'assets/images/onboarding_1.png',
      '시작이 막막한 MI+ROOM 고양이',
    ),
    (
      '큰 과제도 작은 미션으로\n나누면 쉬워져요!',
      '부담 없는 한 단계부터 시작해요.',
      'assets/images/onboarding_3.png',
      '작은 단계로 나누는 생각 중인 MI+ROOM 고양이',
    ),
    (
      '미션을 완료할 때마다\n판사님이 응원해드려요!',
      '긍정적인 판결과 경험치로 차곡차곡 성장해요.',
      'assets/images/onboarding_2.png',
      '판결 체크리스트와 함께 응원하는 MI+ROOM 고양이',
    ),
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _finish() {
    if (widget.onFinished != null) {
      widget.onFinished!();
    } else {
      widget.store.finishOnboarding();
    }
  }

  void next() {
    if (current == pages.length - 1) {
      _finish();
    } else {
      controller.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 148,
                  height: 48,
                  fit: BoxFit.contain,
                  alignment: Alignment.centerLeft,
                  filterQuality: FilterQuality.high,
                  semanticLabel: 'MI+ROOM 로고',
                ),
                TextButton(onPressed: _finish, child: const Text('건너뛰기')),
              ]),
              Expanded(child: PageView.builder(
                controller: controller,
                itemCount: pages.length,
                onPageChanged: (index) => setState(() => current = index),
                itemBuilder: (context, index) {
                  final page = pages[index];
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      // Scale the artwork to the available screen width. Cropped
                      // transparent PNGs avoid the old large blank space.
                      final imageWidth = constraints.maxWidth > 560
                          ? 560.0
                          : constraints.maxWidth;
                      final imageMaxHeight = constraints.maxHeight * 0.62;
                      return Center(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: imageWidth,
                                  maxHeight: imageMaxHeight,
                                ),
                                child: Image.asset(
                                  page.$3,
                                  width: imageWidth,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                  semanticLabel: page.$4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                page.$1,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 26,
                                  height: 1.32,
                                  fontWeight: FontWeight.w900,
                                  color: MiColors.plum,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                page.$2,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 15, color: MiColors.muted),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              )),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(pages.length, (index) => Container(
                width: index == current ? 22 : 8, height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(color: index == current ? MiColors.lavender : MiColors.border, borderRadius: BorderRadius.circular(8)),
              ))),
              const SizedBox(height: 23),
              PurpleButton(label: current == pages.length - 1 ? 'MI+ROOM 시작하기' : '다음', onPressed: next),
            ]),
          ),
        ),
      );
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.store});
  final MiRoomStore store;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool obscure = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void login() {
    if (!email.text.contains('@') || password.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('이메일과 비밀번호를 입력해주세요.')));
      return;
    }
    widget.store.enterDemo(enteredEmail: email.text.trim());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: SingleChildScrollView(
          padding: const EdgeInsets.all(26),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: 68),
            const Icon(Icons.pets_rounded, size: 74, color: MiColors.lavender),
            const SizedBox(height: 12),
            const Text('MI + ROOM', textAlign: TextAlign.center, style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: MiColors.plum)),
            const SizedBox(height: 9),
            const Text('오늘의 작은 시작을 응원할게요', textAlign: TextAlign.center, style: TextStyle(color: MiColors.muted)),
            const SizedBox(height: 64),
            const FieldLabel('이메일'),
            TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'example@email.com')),
            const SizedBox(height: 18),
            const FieldLabel('비밀번호'),
            TextField(controller: password, obscureText: obscure, decoration: InputDecoration(hintText: '비밀번호 입력', suffixIcon: IconButton(onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined)))),
            const SizedBox(height: 26),
            PurpleButton(label: '로그인', onPressed: login),
            const SizedBox(height: 17),
            TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SignupScreen(store: widget.store))), child: const Text('아직 회원이 아니신가요?  회원가입')),
            const SizedBox(height: 28),
            const MiCard(color: MiColors.lavenderPale, child: Text('현재 서버를 통한 계정 인증은 지원하지 않으며, 비밀번호는 저장하지 않습니다.', style: TextStyle(color: MiColors.muted, fontSize: 12))),
          ]),
        )),
      );
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, required this.store});
  final MiRoomStore store;
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool agree = false;
  @override
  void dispose() {
    email.dispose(); password.dispose(); confirm.dispose();
    super.dispose();
  }

  void next() {
    if (!email.text.contains('@') || password.text.length < 6 || password.text != confirm.text || !agree) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('이메일, 비밀번호(6자 이상), 비밀번호 확인과 약관 동의를 확인해주세요.')));
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileSetupScreen(store: widget.store, email: email.text.trim())));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('회원가입')),
        body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
          const Text('만나서 반가워요!', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: MiColors.plum)),
          const SizedBox(height: 10),
          const Text('작은 미션을 시작할 계정을 만들어요.', style: TextStyle(color: MiColors.muted)),
          const SizedBox(height: 32),
          const FieldLabel('이메일'),
          TextField(controller: email, decoration: const InputDecoration(hintText: 'example@email.com'), keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 16),
          const FieldLabel('비밀번호'),
          TextField(controller: password, obscureText: true, decoration: const InputDecoration(hintText: '6자 이상 입력')),
          const SizedBox(height: 16),
          const FieldLabel('비밀번호 확인'),
          TextField(controller: confirm, obscureText: true, decoration: const InputDecoration(hintText: '비밀번호 다시 입력')),
          const SizedBox(height: 15),
          CheckboxListTile(value: agree, onChanged: (value) => setState(() => agree = value ?? false), title: const Text('로그인 정보 저장 안내를 확인했습니다', style: TextStyle(fontSize: 14)), controlAffinity: ListTileControlAffinity.leading, contentPadding: EdgeInsets.zero),
          const SizedBox(height: 27),
          PurpleButton(label: '다음', onPressed: next),
          const SizedBox(height: 10),
          const Text('계정 인증 기능은 추후 서버 연동 시 제공됩니다.', style: TextStyle(color: MiColors.muted, fontSize: 12)),
        ])),
      );
}

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.store, required this.email});
  final MiRoomStore store;
  final String email;
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final nickname = TextEditingController(text: '아기판사');
  @override
  void dispose() {nickname.dispose();super.dispose();}
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('프로필 설정')),
        body: SafeArea(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
          const SizedBox(height: 30),
          const CircleAvatar(radius: 58, backgroundColor: MiColors.lavenderSoft, child: Icon(Icons.pets_rounded, size: 64, color: MiColors.lavender)),
          const SizedBox(height: 26),
          const FieldLabel('내 판사의 이름을 정해주세요'),
          TextField(controller: nickname, maxLength: 12, decoration: const InputDecoration(hintText: '예: 아기판사')),
          const Spacer(),
          PurpleButton(label: '다음', onPressed: () {
            if (nickname.text.trim().isEmpty) return;
            Navigator.push(context, MaterialPageRoute(builder: (_) => StartSetupScreen(store: widget.store, email: widget.email, nickname: nickname.text.trim())));
          }),
        ]))),
      );
}

class StartSetupScreen extends StatefulWidget {
  const StartSetupScreen({super.key, required this.store, required this.email, required this.nickname});
  final MiRoomStore store;
  final String email;
  final String nickname;
  @override
  State<StartSetupScreen> createState() => _StartSetupScreenState();
}

class _StartSetupScreenState extends State<StartSetupScreen> {
  int goal = 3;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('시작 준비')),
        body: SafeArea(child: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: 38),
          const Text('하루에 몇 개의 작은 미션을\n완료해볼까요?', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: MiColors.plum)),
          const SizedBox(height: 14),
          const Text('목표는 언제든 설정에서 바꿀 수 있어요.', style: TextStyle(color: MiColors.muted)),
          const SizedBox(height: 42),
          Wrap(spacing: 11, runSpacing: 11, children: [1, 2, 3, 5].map((value) => ChoiceChip(label: Text('$value개'), selected: goal == value, onSelected: (_) => setState(() => goal = value))).toList()),
          const Spacer(),
          PurpleButton(label: '시작하기', onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
            widget.store.enterDemo(enteredEmail: widget.email, name: widget.nickname, goal: goal);
          }),
        ]))),
      );
}
