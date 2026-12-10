import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'growth_screens.dart';
import 'history_screen.dart';
import 'task_screens.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.store});
  final MiRoomStore store;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: store,
        builder: (context, _) => Scaffold(
          body: SafeArea(child: IndexedStack(index: store.selectedTab, children: [
            _HomeTab(store: store),
            GrowthTab(store: store),
            HistoryTab(store: store),
            SettingsTab(store: store),
          ])),
          bottomNavigationBar: SafeArea(top: false, child: NavigationBar(
            height: 70,
            backgroundColor: Colors.white,
            selectedIndex: store.selectedTab,
            indicatorColor: MiColors.lavenderSoft,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            onDestinationSelected: store.setTab,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: '홈'),
              NavigationDestination(icon: Icon(Icons.pets_outlined), selectedIcon: Icon(Icons.pets), label: '내 판사'),
              NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: '기록'),
              NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: '설정'),
            ],
          )),
        ),
      );
}

class _HomeTab extends StatefulWidget {
  const _HomeTab({required this.store});
  final MiRoomStore store;

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> with WidgetsBindingObserver {
  MiRoomStore get store => widget.store;

  static const _speechKey = 'mi_room_last_judge_speech';
  static const _speeches = <String>[
    '오늘도\n실천해보자!',
    '딱 5분만\n시작해보자!',
    '작은 시작도\n멋진 거야!',
    '천천히 해도\n괜찮아!',
    '오늘도\n할 수 있어!',
    '한 걸음씩\n가보자!',
    '완벽보다\n시작이 먼저!',
    '미션 하나만\n도전해볼까?',
    '시작한 너에게\n박수를!',
    '오늘도\n성장 중이야!',
  ];

  final _random = Random();
  final _prefs = SharedPreferencesAsync();
  int _speechIndex = 0;
  bool _changingSpeech = false;
  late int _previousTab;

  @override
  void initState() {
    super.initState();
    _previousTab = store.selectedTab;
    WidgetsBinding.instance.addObserver(this);
    store.addListener(_onTabChanged);
    _changeSpeech(); // 앱을 새로 실행하거나 홈이 생성될 때
  }

  void _onTabChanged() {
    final currentTab = store.selectedTab;
    if (_previousTab != 0 && currentTab == 0) {
      _changeSpeech(); // 다른 탭에서 홈으로 돌아올 때
    }
    _previousTab = currentTab;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && store.selectedTab == 0) {
      _changeSpeech(); // 다른 앱으로 갔다가 돌아올 때
    }
  }

  @override
  void didUpdateWidget(covariant _HomeTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      oldWidget.store.removeListener(_onTabChanged);
      _previousTab = store.selectedTab;
      store.addListener(_onTabChanged);
    }
  }

  @override
  void dispose() {
    store.removeListener(_onTabChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _changeSpeech() async {
    if (_changingSpeech) return;
    _changingSpeech = true;
    try {
      final last = await _prefs.getInt(_speechKey) ?? -1;
      // 처음엔 임의 선택, 이후에는 직전 문구를 제외하고 임의 선택
      final next = last < 0 || last >= _speeches.length
          ? _random.nextInt(_speeches.length)
          : (last + 1 + _random.nextInt(_speeches.length - 1)) % _speeches.length;
      if (mounted) setState(() => _speechIndex = next);
      await _prefs.setInt(_speechKey, next);
    } catch (_) {
      // 기기 저장에 실패해도 문구 교체는 동작하도록 처리
      if (mounted) setState(() => _speechIndex = (_speechIndex + 1) % _speeches.length);
    } finally {
      _changingSpeech = false;
    }
  }

  Widget _judgeImage() {
    // 기존 배경 이미지의 말풍선 텍스트 부분만 흰색으로 덮고
    // Flutter 텍스트를 위에 올립니다. 고양이 그림은 그대로 유지됩니다.
    const imageWidth = 505.0;
    const imageHeight = 316.0;
    const viewHeight = 230.0;
    return LayoutBuilder(builder: (context, constraints) {
      final viewWidth = constraints.maxWidth;
      final scale = max(viewWidth / imageWidth, viewHeight / imageHeight);
      final dx = (viewWidth - imageWidth * scale) / 2;
      final dy = (viewHeight - imageHeight * scale) / 2;

      return SizedBox(
        height: viewHeight,
        child: Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned.fill(
            child: Image.asset('assets/images/judge_hero.png', fit: BoxFit.cover),
          ),
          Positioned(
            left: dx + 44 * scale,
            top: dy + 37 * scale,
            width: 119 * scale,
            height: 63 * scale,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _changeSpeech,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(11 * scale),
                ),
                padding: EdgeInsets.all(2 * scale),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _speeches[_speechIndex],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24 * scale,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                      color: MiColors.plum,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ]),
      );
    });
  }

  // 홈에서 다른 페이지를 연 뒤, 뒤로 돌아와 홈이 다시 나타나면 문구 갱신.
  // (앱 재실행이나 탭 전환과 달리 Navigator.push / pop 복귀를 감지)
  Future<void> _openPage(BuildContext context, Widget page) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => page),
    );
    if (!mounted || store.selectedTab != 0) return;
    await _changeSpeech();
  }

  void openMission(BuildContext context, MissionSelection selection) {
    _openPage(context, MissionFocusScreen(store: store, selection: selection));
  }

  // 오른쪽 동그라미를 누를 때마다 완료 ↔ 미완료로 전환합니다.
  // 같은 미션을 연속 터치하는 동안에는 저장이 끝날 때까지 중복 입력을 막습니다.
  final Set<String> _updatingMissionKeys = <String>{};

  Future<void> _toggleMissionFromHome(MissionSelection selection) async {
    final mission = selection.mission;
    final key = '${selection.task.id}::${mission.id}';
    if (_updatingMissionKeys.contains(key)) return;
    final wasDone = mission.done;
    final previousRank = store.judgeTitle;
    setState(() => _updatingMissionKeys.add(key));

    bool success = false;
    try {
      success = wasDone
          ? await store.uncompleteMission(selection.task.id, mission.id)
          : await store.completeMission(selection.task.id, mission.id);
    } finally {
      if (mounted) setState(() => _updatingMissionKeys.remove(key));
    }
    if (!mounted) return;

    String message;
    if (!success) {
      message = '미션 상태를 변경할 수 없었어요.';
    } else if (wasDone) {
      message = '↩ 체크 해제! 미션을 다시 시작할 수 있어요.';
    } else if (previousRank != store.judgeTitle) {
      message = '✅ 미션 완료! +30 XP · 🎉 ${store.judgeTitle} 승진!';
    } else {
      message = '✅ 미션 완료! +30 XP · 잘했어요!';
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final allMissions = <MissionSelection>[];
    final pending = <MissionSelection>[];
    for (final task in store.tasks) {
      for (final mission in task.missions) {
        final selection = MissionSelection(task, mission);
        allMissions.add(selection);
        if (!mission.done) pending.add(selection);
      }
    }
    final today = DateTime.now();
    return ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 26), children: [
      const Text('MI + ROOM', style: TextStyle(fontSize: 28, color: MiColors.plum, fontWeight: FontWeight.w900)),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: Text(koreanDate(today), style: const TextStyle(fontSize: 18, color: MiColors.ink, fontWeight: FontWeight.w900))),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          constraints: const BoxConstraints(maxWidth: 180),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Text('⚖️', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 5),
            Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Lv.${store.level} ${store.judgeTitle}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
              const SizedBox(height: 3),
              ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: store.levelProgress / 100, backgroundColor: MiColors.lavenderSoft, color: MiColors.lavender, minHeight: 6)),
            ])),
          ]),
        ),
      ]),
      const SizedBox(height: 6),
      ClipRRect(borderRadius: BorderRadius.circular(18), child: _judgeImage()),
      const SizedBox(height: 6),
      PurpleButton(
        label: pending.isEmpty ? '새로운 미션 만들기' : '오늘의 미션 시작',
        onPressed: () {
          if (pending.isNotEmpty) {
            openMission(context, pending.first);
          } else {
            _openPage(context, TaskCreateScreen(store: store));
          }
        },
      ),
      const SizedBox(height: 24),
      SectionLabel('⭐ 오늘의 미션', trailing: TextButton(
        onPressed: () => _openPage(context, TaskListScreen(store: store)),
        child: const Text('전체 보기 ›', style: TextStyle(color: MiColors.lavender, fontWeight: FontWeight.w800)),
      )),
      const SizedBox(height: 9),
      MiCard(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: allMissions.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(18),
                child: Text('아직 미션이 없어요.\n새 과제를 등록해서 작은 시작을 만들어보세요!'),
              )
            : Column(
                children: allMissions.take(4).map((selection) {
                  final done = selection.mission.done;
                  final missionKey = '${selection.task.id}::${selection.mission.id}';
                  final saving = _updatingMissionKeys.contains(missionKey);
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: done ? null : () => openMission(context, selection),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                      child: Row(
                        children: [
                          Container(
                            width: 43,
                            height: 43,
                            decoration: BoxDecoration(
                              color: done ? MiColors.lavenderSoft : MiColors.lavender,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: done
                                ? const Icon(Icons.check_rounded, color: MiColors.lavender)
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              selection.mission.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                color: done ? MiColors.muted : MiColors.ink,
                                decoration: done ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          ),
                          // 행을 누르면 타이머 화면, 동그라미를 누르면 체크/해제.
                          IconButton(
                            tooltip: done ? '완료 체크 해제하기' : '미션 바로 완료하기',
                            onPressed: saving
                                ? null
                                : () => _toggleMissionFromHome(selection),
                            icon: saving
                                ? const SizedBox(
                                    width: 22, height: 22,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Container(
                                    width: 30,
                                    height: 30,
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                      border: Border.all(color: Colors.black, width: 2),
                                    ),
                                    child: done
                                        ? Container(
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: MiColors.lavender,
                                            ),
                                          )
                                        : null,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
      ),
      const SizedBox(height: 14),
      InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => store.setTab(2),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: MiColors.lavenderSoft, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white, width: 2)),
          child: const Row(children: [
            Icon(Icons.receipt_long_rounded, color: MiColors.lavender, size: 34),
            SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('판결 기록', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
              Text('오늘의 미션과 결과를 확인해봐요', style: TextStyle(color: MiColors.muted, fontSize: 12)),
            ])),
            Icon(Icons.chevron_right),
          ]),
        ),
      ),
      const SizedBox(height: 15),
      OutlinedButton.icon(
        onPressed: () => _openPage(context, TaskCreateScreen(store: store)),
        icon: const Icon(Icons.add), label: const Text('새 과제 등록하기'),
        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), foregroundColor: MiColors.plum, side: const BorderSide(color: MiColors.lavender)),
      ),
    ]);
  }
}

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key, required this.store});
  final MiRoomStore store;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
        const SizedBox(height: 16),
        const Text('설정', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: MiColors.plum)),
        const SizedBox(height: 25),
        MiCard(child: Column(children: [
          ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.person_outline), title: const Text('내 정보'), subtitle: Text('${store.nickname}  ·  ${store.email}')),
          const Divider(),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('알림 받기'), subtitle: const Text('설정 상태만 저장됩니다 (실제 푸시 알림 미구현)'), value: store.notifications, onChanged: store.setNotifications),
          const Divider(),
          ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.flag_outlined), title: const Text('하루 목표 미션'), trailing: DropdownButton<int>(value: store.dailyGoal, items: [1, 2, 3, 5].map((goal) => DropdownMenuItem(value: goal, child: Text('$goal개'))).toList(), onChanged: (goal) {if (goal != null) store.setDailyGoal(goal); })),
        ])),
        const SizedBox(height: 18),
        MiCard(child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.restart_alt_rounded, color: MiColors.lavender),
          title: const Text('판사 레벨 초기화'),
          subtitle: const Text('Lv.1 아기판사 · 0/100 XP로 되돌리기'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final shouldReset = await showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('판사 레벨을 초기화할까요?'),
                content: const Text('레벨과 경험치가 초기화돼요.\n기존 과제와 판결 기록은 유지됩니다.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: const Text('취소'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: const Text('초기화'),
                  ),
                ],
              ),
            );
            if (shouldReset == true) {
              await store.resetJudgeLevel();
            }
          },
        )),
        const SizedBox(height: 14),
        MiCard(child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.delete_sweep_outlined, color: MiColors.lavender),
          title: const Text('판결 기록 초기화'),
          subtitle: const Text('판결 내역과 성취 통계만 삭제하기'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            if (store.records.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('삭제할 판결 기록이 없어요.')),
              );
              return;
            }
            final count = store.records.length;
            final shouldClear = await showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('판결 기록을 초기화할까요?'),
                content: Text('기록 $count개와 성취 통계가 삭제돼요.\n'
                    '삭제한 기록은 복구할 수 없어요.\n\n'
                    '과제, 미션 체크 상태, 레벨과 경험치는 그대로 유지돼요.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: const Text('취소'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: const Text('기록 삭제'),
                  ),
                ],
              ),
            );
            if (shouldClear != true) return;
            await store.clearJudgmentHistory();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('판결 기록이 초기화됐어요.')),
            );
          },
        )),
        const SizedBox(height: 22),
        PurpleButton(label: '로그아웃', onPressed: store.logout, secondary: true),
        const SizedBox(height: 18),
        const Text('MI+ROOM v0.1  ·  Flutter 데모\n계정 인증과 서버 연동은 아직 구현되지 않았습니다.', textAlign: TextAlign.center, style: TextStyle(color: MiColors.muted, fontSize: 12)),
      ]);
}
