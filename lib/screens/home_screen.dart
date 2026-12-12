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
import 'reschedule_encouragement_screen.dart';
import 'profile_edit_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.store});
  final MiRoomStore store;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: store,
        builder: (context, _) => Scaffold(
          backgroundColor: const Color(0xFFFAF8FF),
          body: SafeArea(
            child: IndexedStack(index: store.selectedTab, children: [
              _HomeTab(store: store),
              GrowthTab(store: store),
              HistoryTab(store: store),
              SettingsTab(store: store),
            ]),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              height: 64,
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFEEE9F2))),
              ),
              child: Row(children: [
                _MiBottomItem(
                  icon: Icons.home_outlined, selectedIcon: Icons.home_rounded,
                  label: '홈', index: 0, selectedIndex: store.selectedTab,
                  onTap: store.setTab,
                ),
                _MiBottomItem(
                  icon: Icons.pets_outlined, selectedIcon: Icons.pets_rounded,
                  label: '내 판사', index: 1, selectedIndex: store.selectedTab,
                  onTap: store.setTab,
                ),
                _MiBottomItem(
                  icon: Icons.receipt_long_outlined,
                  selectedIcon: Icons.receipt_long_rounded,
                  label: '기록', index: 2, selectedIndex: store.selectedTab,
                  onTap: store.setTab,
                ),
                _MiBottomItem(
                  icon: Icons.settings_outlined,
                  selectedIcon: Icons.settings_rounded,
                  label: '설정', index: 3, selectedIndex: store.selectedTab,
                  onTap: store.setTab,
                ),
              ]),
            ),
          ),
        ),
      );
}

// 탭은 작게, 터치 영역은 충분히 크게 유지합니다 (각 탭 64px 높이).
class _MiBottomItem extends StatelessWidget {
  const _MiBottomItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.index,
    required this.selectedIndex,
    required this.onTap,
  });
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int index;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final selected = index == selectedIndex;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: () => onTap(index),
          child: Padding(
            padding: const EdgeInsets.only(top: 7, bottom: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 28,
                  width: 54,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFFEEE5FA) : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(selected ? selectedIcon : icon,
                    size: 22,
                    color: selected ? const Color(0xFF895CC7) : const Color(0xFF877E8D)),
                ),
                const SizedBox(height: 3),
                Text(label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                    color: selected ? const Color(0xFF895CC7) : const Color(0xFF877E8D),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
    return LayoutBuilder(builder: (context, constraints) {
      final viewWidth = constraints.maxWidth;
      // 기존 배경을 거의 다 보여주면서 상하 여백만 살짝 줄입니다.
      final viewHeight = viewWidth * 0.55;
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
    // 자식 단계가 있는 미션은 홈에서 바로 완료 처리하지 않고
    // 세부 체크리스트로 이동합니다. +30 XP는 모든 단계 완료 시 한 번만 지급.
    if (!mission.done && mission.substeps.isNotEmpty) {
      openMission(context, selection);
      return;
    }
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

    // 체크 해제는 조용히 처리하고, 새로 완료한 경우에만 판사냥이 축하 팝업.
    if (success && !wasDone) {
      await showMiRoomMissionSuccessDialog(
        context,
        missionTitle: mission.title,
        // MIROOM_COMPLETE_LABEL_V42: 모든 미션을 마쳤는지 화면으로 전달
        isTaskComplete: selection.task.isCompleted,
        promotedFrom: previousRank != store.judgeTitle ? previousRank : null,
        promotedTo: store.judgeTitle,
      );
      return;
    }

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

  // 일러스트 대신 작은 의미 있는 아이콘을 넣어 빈 보라 네모를 없앱니다.
  IconData _iconForMission(String title) {
    if (title.contains('자료') || title.contains('강의') || title.contains('책')) {
      return Icons.menu_book_rounded;
    }
    if (title.contains('집중') || title.contains('분') || title.contains('공부')) {
      return Icons.timer_outlined;
    }
    if (title.contains('레포트') || title.contains('작성') || title.contains('목차')) {
      return Icons.edit_note_rounded;
    }
    if (title.contains('발표') || title.contains('슬라이드')) {
      return Icons.co_present_rounded;
    }
    return Icons.checklist_rounded;
  }

  // 기능은 체크박스지만 모양은 사용자 피그마 시안의 라디오 버튼입니다.
  Widget _missionRadio(bool done, bool saving) {
    if (saving) {
      return const SizedBox(
        width: 24, height: 24,
        child: CircularProgressIndicator(strokeWidth: 2, color: MiColors.lavender),
      );
    }
    return Container(
      width: 27, height: 27,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF28232D), width: 1.7),
      ),
      child: done
          ? const DecoratedBox(decoration: BoxDecoration(
              shape: BoxShape.circle, color: Color(0xFF9D73DD)))
          : null,
    );
  }

  Widget _missionRow(MissionSelection selection) {
    final done = selection.mission.done;
    final key = '${selection.task.id}::${selection.mission.id}';
    final saving = _updatingMissionKeys.contains(key);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(children: [
        Container(
          height: 39, width: 39,
          decoration: BoxDecoration(
            color: done ? const Color(0xFFF3EFF8) : const Color(0xFFF0E8FA),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Icon(_iconForMission(selection.mission.title),
            size: 20,
            color: done ? const Color(0xFFB9ABCC) : const Color(0xFF9670CF)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: done ? null : () => openMission(context, selection),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(selection.mission.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: done ? const Color(0xFFA59AAC) : const Color(0xFF3D3547),
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (selection.mission.substeps.isNotEmpty)
                    Text('작은 단계 ${selection.mission.doneSubstepCount}/${selection.mission.substeps.length}',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF8E829B))),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: done ? '완료 체크 해제' : (selection.mission.substeps.isNotEmpty ? '작은 단계 체크하기' : '미션 완료로 표시'),
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          onPressed: saving ? null : () => _toggleMissionFromHome(selection),
          icon: _missionRadio(done, saving),
        ),
      ]),
    );
  }

  // MIROOM_RESCHEDULE_ENCOURAGEMENT_V44: show feedback after a successful save.
  Future<void> _moveOverdueToTomorrow(StudyTask task) async {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day)
        .add(const Duration(days: 1));
    final updated = await store.rescheduleTask(task.id, tomorrow);
    if (!mounted) return;
    if (!updated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('일정을 변경하지 못했어요. 다시 시도해 주세요.')),
      );
      return;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RescheduleEncouragementScreen(
          store: store,
          task: task,
          newDueDate: tomorrow,
          openDetailOnPlan: true,
        ),
      ),
    );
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
    final overdueTasks = store.tasks.where(miRoomIsOverdue).toList()
      ..sort((a, b) => a.dueAt!.compareTo(b.dueAt!));
    const primary = Color(0xFF9D73DD);
    const dark = Color(0xFF402A47);
    const muted = Color(0xFF8E829B);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 36),
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 150,
                    height: 41,
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    semanticLabel: 'MI+ROOM 로고',
                  ),
                  const SizedBox(height: 2),
                  Text(koreanDate(today), style: const TextStyle(
                    fontSize: 12, color: muted, fontWeight: FontWeight.w500)),
                ],
              )),
              Container(
                width: 154,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFEFE8F4)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('⚖️  Lv.${store.level} ${store.judgeTitle}',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12,
                      color: dark, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: store.levelProgress / 100,
                      minHeight: 5,
                      backgroundColor: const Color(0xFFEEE7F7),
                      color: primary,
                    ),
                  ),
                ]),
              ),
            ]),
            const SizedBox(height: 15),
            ClipRRect(
              borderRadius: BorderRadius.circular(21),
              child: _judgeImage(),
            ),
            const SizedBox(height: 11),
            SizedBox(
              height: 51,
              child: FilledButton.icon(
                onPressed: () {
                  if (pending.isNotEmpty) {
                    openMission(context, pending.first);
                  } else {
                    _openPage(context, TaskCreateScreen(store: store));
                  }
                },
                icon: Icon(pending.isEmpty ? Icons.add_rounded : Icons.play_arrow_rounded, size: 21),
                label: Text(pending.isEmpty ? '새로운 미션 만들기' : '오늘의 미션 시작',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            if (overdueTasks.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8F0),
                  border: Border.all(color: const Color(0xFFF4DFC9)),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.event_available_outlined,
                        size: 19, color: Color(0xFFA66C41)),
                      const SizedBox(width: 7),
                      Expanded(child: Text(
                        '마감 지난 과제 ${overdueTasks.length}개',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13, color: Color(0xFF805737)),
                      )),
                      TextButton(
                        onPressed: () => _openPage(context, TaskListScreen(
                          store: store,
                          initialFilter: MiRoomTaskFilter.overdue,
                        )),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF9064BD),
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('모두 보기', style: TextStyle(fontSize: 12)),
                      ),
                    ]),
                    Text(overdueTasks.first.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                        color: Color(0xFF3F3343))),
                    const SizedBox(height: 4),
                    const Text('못 끝냈어도 괜찮아요. 일정을 다시 잡아볼까요?',
                      style: TextStyle(fontSize: 11, color: Color(0xFF8F7E88))),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(child: OutlinedButton(
                        onPressed: () => _moveOverdueToTomorrow(overdueTasks.first),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF805737),
                          minimumSize: const Size.fromHeight(35),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                        child: const Text('내일로 이월', style: TextStyle(fontSize: 12)),
                      )),
                      const SizedBox(width: 8),
                      Expanded(child: FilledButton(
                        onPressed: () => _openPage(context, TaskDetailScreen(
                          store: store, taskId: overdueTasks.first.id,
                        )),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF9D73DD),
                          minimumSize: const Size.fromHeight(35),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                        child: const Text('다시 계획하기', style: TextStyle(fontSize: 12)),
                      )),
                    ]),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Row(children: [
              const Expanded(child: Text('오늘의 미션', style: TextStyle(
                fontSize: 19, fontWeight: FontWeight.w900, color: dark))),
              TextButton(
                onPressed: () => _openPage(context, TaskListScreen(store: store)),
                style: TextButton.styleFrom(foregroundColor: primary, padding: EdgeInsets.zero),
                child: const Text('전체 보기  ›', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 4),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(21),
                border: Border.all(color: const Color(0xFFF0EAF4)),
              ),
              padding: const EdgeInsets.fromLTRB(15, 14, 15, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Expanded(child: Text('전체 미션 진행률', style: TextStyle(
                    fontSize: 12, color: muted, fontWeight: FontWeight.w600))),
                  Text('${store.doneMissionCount}/${store.missionCount}개',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: dark)),
                ]),
                const SizedBox(height: 9),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: store.overallProgress,
                    minHeight: 6,
                    color: primary,
                    backgroundColor: const Color(0xFFF0EBF6),
                  ),
                ),
                const SizedBox(height: 8),
                Text(store.missionCount == 0
                  ? '미션을 등록하면 진행률을 확인할 수 있어요.'
                  : '작은 미션을 하나씩 완료해봐요!',
                  style: const TextStyle(fontSize: 11, color: muted)),
                const SizedBox(height: 10),
                if (allMissions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text(
                      '아직 등록한 미션이 없어요.\n아래에서 첫 과제를 추가해봐요!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: muted, height: 1.5),
                    )),
                  )
                else
                  ...allMissions.take(3).toList().asMap().entries.map((entry) => Column(
                    children: [
                      if (entry.key > 0)
                        const Divider(height: 1, thickness: 0.7, color: Color(0xFFF2EEF6)),
                      _missionRow(entry.value),
                    ],
                  )),
                if (allMissions.length > 3) ...[
                  const SizedBox(height: 7),
                  Center(child: TextButton(
                    onPressed: () => _openPage(context, TaskListScreen(store: store)),
                    child: Text('나머지 ${allMissions.length - 3}개 미션 더 보기',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  )),
                ],
              ]),
            ),
            const SizedBox(height: 14),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => store.setTab(2),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1EAF9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(children: [
                  Icon(Icons.receipt_long_rounded, size: 23, color: primary),
                  SizedBox(width: 12),
                  Expanded(child: Text('판결 기록', style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w800, color: dark))),
                  Icon(Icons.chevron_right_rounded, size: 21, color: primary),
                ]),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 49,
              child: OutlinedButton.icon(
                onPressed: () => _openPage(context, TaskCreateScreen(store: store)),
                icon: const Icon(Icons.add_rounded, size: 21),
                label: const Text('새 과제 등록하기',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: dark,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFDDD0EF)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
          ListTile(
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
          ),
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
        const Text('MI+ROOM  ·  앱 정보\n현재 서버 계정 인증 기능은 연결되어 있지 않습니다.', textAlign: TextAlign.center, style: TextStyle(color: MiColors.muted, fontSize: 12)),
      ]);
}
