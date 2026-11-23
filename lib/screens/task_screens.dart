import 'dart:async';
import 'package:flutter/material.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/ui.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key, required this.store});
  final MiRoomStore store;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('내 과제 목록')),
    body: AnimatedBuilder(animation: store, builder: (context, _) => ListView(
      padding: const EdgeInsets.all(20),
      children: [
        SectionLabel('작은 시작을 모아봐요 🌱'),
        const SizedBox(height: 15),
        ...store.tasks.map((task) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TaskDetailScreen(store: store, taskId: task.id))), child: MiCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(task.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
            const SizedBox(height: 9),
            Row(children: [
              Text('${task.completedCount}/${task.missions.length}개 완료', style: const TextStyle(color: MiColors.muted)),
              const Spacer(),
              if (task.dueAt != null) Text('마감 ${shortDate(task.dueAt!)}', style: const TextStyle(color: MiColors.muted, fontSize: 12)),
            ]),
            const SizedBox(height: 9),
            ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: task.missions.isEmpty ? 0 : task.completedCount / task.missions.length, minHeight: 8, backgroundColor: MiColors.lavenderSoft, color: MiColors.lavender)),
          ]))),
        )),
        if (store.tasks.isEmpty) const MiCard(child: Text('아직 과제가 없어요. 첫 과제를 등록해보세요!')),
        const SizedBox(height: 12),
        PurpleButton(label: '새 과제 등록하기', icon: Icons.add, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TaskCreateScreen(store: store)))),
      ],
    )),
  );
}

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.store, required this.taskId});
  final MiRoomStore store;
  final String taskId;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: store, builder: (context, _) {
    final matches = store.tasks.where((task) => task.id == taskId);
    if (matches.isEmpty) return const Scaffold(body: Center(child: Text('과제를 찾을 수 없어요.')));
    final task = matches.first;
    return Scaffold(
      appBar: AppBar(title: const Text('과제 상세')),
      body: ListView(padding: const EdgeInsets.all(22), children: [
        Text(task.title, style: const TextStyle(color: MiColors.plum, fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text('${task.completedCount}/${task.missions.length}개 완료${task.dueAt == null ? '' : ' · 마감 ${shortDate(task.dueAt!)}'}', style: const TextStyle(color: MiColors.muted)),
        if (task.note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 15), child: Text(task.note)),
        const SizedBox(height: 25),
        const SectionLabel('단계별 미션'),
        const SizedBox(height: 12),
        ...task.missions.asMap().entries.map((entry) {
          final mission = entry.value;
          return Padding(padding: const EdgeInsets.only(bottom: 10), child: InkWell(
            onTap: mission.done ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => MissionFocusScreen(store: store, selection: MissionSelection(task, mission)))),
            child: MiCard(child: Row(children: [
              Container(width: 39, height: 39, alignment: Alignment.center, decoration: BoxDecoration(color: MiColors.lavenderSoft, borderRadius: BorderRadius.circular(12)), child: Text('${entry.key + 1}', style: const TextStyle(fontWeight: FontWeight.w900, color: MiColors.plum))),
              const SizedBox(width: 11),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(mission.title, style: TextStyle(fontWeight: FontWeight.w800, decoration: mission.done ? TextDecoration.lineThrough : null)), Text('${mission.minutes}분', style: const TextStyle(color: MiColors.muted, fontSize: 12))])),
              Icon(mission.done ? Icons.check_circle : Icons.chevron_right, color: MiColors.lavender),
            ])),
          ));
        }),
        if (task.isCompleted) const MiCard(color: MiColors.lavenderSoft, child: Text('🎉 모든 미션을 완료했어요! 멋진 판결입니다.')),
      ]),
    );
  });
}

class TaskCreateScreen extends StatefulWidget {
  const TaskCreateScreen({super.key, required this.store});
  final MiRoomStore store;
  @override
  State<TaskCreateScreen> createState() => _TaskCreateScreenState();
}

class _TaskCreateScreenState extends State<TaskCreateScreen> {
  final title = TextEditingController();
  final note = TextEditingController();
  DateTime? dueAt;
  int minutes = 20;

  @override
  void dispose() { title.dispose(); note.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('새 과제 등록')),
    body: SafeArea(child: Padding(padding: const EdgeInsets.all(22), child: Column(children: [
      Expanded(child: ListView(children: [
        const SectionLabel('무슨 일을 시작해볼까요?'),
        const SizedBox(height: 22),
        const FieldLabel('과제명 *'),
        TextField(controller: title, maxLength: 40, decoration: const InputDecoration(hintText: '예: 전공 레포트 작성하기')),
        const SizedBox(height: 8),
        const FieldLabel('마감일 (선택)'),
        InkWell(onTap: () async {
          final now = DateTime.now();
          final picked = await showDatePicker(context: context, initialDate: dueAt ?? now, firstDate: DateTime(now.year - 1), lastDate: DateTime(now.year + 10));
          if (picked != null) setState(() => dueAt = picked);
        }, child: InputDecorator(decoration: const InputDecoration(prefixIcon: Icon(Icons.calendar_month_outlined)), child: Text(dueAt == null ? '날짜 선택' : koreanDate(dueAt!)))),
        const SizedBox(height: 21),
        const FieldLabel('기본 미션 집중 시간'),
        Wrap(spacing: 9, children: [5, 10, 20, 30].map((value) => ChoiceChip(label: Text('$value분'), selected: minutes == value, onSelected: (_) => setState(() => minutes = value))).toList()),
        const SizedBox(height: 21),
        const FieldLabel('메모 (선택)'),
        TextField(controller: note, maxLines: 3, decoration: const InputDecoration(hintText: '과제에 대한 간단한 메모를 남겨주세요.')),
      ])),
      PurpleButton(label: '작은 미션 만들기', onPressed: () {
        if (title.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('과제명을 입력해주세요.')));
          return;
        }
        Navigator.push(context, MaterialPageRoute(builder: (_) => MissionEditorScreen(store: widget.store, taskTitle: title.text.trim(), dueAt: dueAt, note: note.text.trim(), minutes: minutes)));
      }),
    ]))),
  );
}

class MissionEditorScreen extends StatefulWidget {
  const MissionEditorScreen({super.key, required this.store, required this.taskTitle, required this.dueAt, required this.note, required this.minutes});
  final MiRoomStore store;
  final String taskTitle;
  final DateTime? dueAt;
  final String note;
  final int minutes;
  @override
  State<MissionEditorScreen> createState() => _MissionEditorScreenState();
}

class _MissionEditorScreenState extends State<MissionEditorScreen> {
  late final List<TextEditingController> controllers;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final isReport = widget.taskTitle.contains('레포트') || widget.taskTitle.contains('보고서');
    controllers = (isReport
      ? ['자료 열기', '목차 작성하기', '첫 문단 작성하기']
      : ['필요한 자료 준비하기', '가장 쉬운 부분 시작하기', '10분 동안 진행하기'])
        .map((value) => TextEditingController(text: value)).toList();
  }

  @override
  void dispose() {for (final controller in controllers) { controller.dispose(); } super.dispose();}

  Future<void> saveTask() async {
    if (saving) return;
    final titles = controllers.map((value) => value.text.trim()).where((value) => value.isNotEmpty).toList();
    if (titles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('미션을 하나 이상 입력해주세요.')));
      return;
    }
    setState(() => saving = true);
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final task = StudyTask(
      id: id,
      title: widget.taskTitle,
      dueAt: widget.dueAt,
      note: widget.note,
      createdAt: DateTime.now(),
      missions: titles.asMap().entries.map((entry) => SmallMission(id: '$id-${entry.key}', title: entry.value, minutes: widget.minutes)).toList(),
    );
    await widget.store.addTask(task);
    if (!mounted) return;
    widget.store.setTab(0);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('미션 나누기')),
    body: SafeArea(child: Padding(padding: const EdgeInsets.all(22), child: Column(children: [
      MiCard(color: MiColors.lavenderPale, child: Row(children: [
        const Icon(Icons.description_outlined, color: MiColors.lavender, size: 28),
        const SizedBox(width: 12),
        Expanded(child: Text(widget.taskTitle, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18))),
      ])),
      const SizedBox(height: 21),
      const Align(alignment: Alignment.centerLeft, child: Text('작은 단계부터 시작해요. 순서를 바꿀 수도 있어요!', style: TextStyle(color: MiColors.muted))),
      const SizedBox(height: 9),
      Expanded(child: ReorderableListView.builder(
        buildDefaultDragHandles: false,
        itemCount: controllers.length,
        onReorder: (oldIndex, newIndex) => setState(() {
          if (newIndex > oldIndex) newIndex -= 1;
          final item = controllers.removeAt(oldIndex);
          controllers.insert(newIndex, item);
        }),
        itemBuilder: (context, index) => Padding(
          key: ObjectKey(controllers[index]),
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            CircleAvatar(backgroundColor: MiColors.lavenderSoft, radius: 18, child: Text('${index + 1}', style: const TextStyle(color: MiColors.plum, fontWeight: FontWeight.w900))),
            const SizedBox(width: 9),
            Expanded(child: TextField(controller: controllers[index], maxLength: 35, decoration: const InputDecoration(counterText: '', hintText: '미션 입력'))),
            IconButton(onPressed: controllers.length <= 1 ? null : () => setState(() { controllers.removeAt(index).dispose(); }), icon: const Icon(Icons.remove_circle_outline)),
            ReorderableDragStartListener(index: index, child: const Icon(Icons.drag_handle, color: MiColors.muted)),
          ]),
        ),
      )),
      OutlinedButton.icon(onPressed: () => setState(() => controllers.add(TextEditingController())), icon: const Icon(Icons.add), label: const Text('미션 추가'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48))),
      const SizedBox(height: 12),
      PurpleButton(label: saving ? '저장 중...' : '저장하고 홈으로', onPressed: saving ? null : saveTask),
    ]))),
  );
}

class MissionFocusScreen extends StatefulWidget {
  const MissionFocusScreen({super.key, required this.store, required this.selection});
  final MiRoomStore store;
  final MissionSelection selection;
  @override
  State<MissionFocusScreen> createState() => _MissionFocusScreenState();
}

class _MissionFocusScreenState extends State<MissionFocusScreen> {
  Timer? timer;
  late int remaining;
  bool playing = false;
  bool finishing = false;

  int get duration => widget.selection.mission.minutes * 60;
  @override
  void initState() {super.initState(); remaining = duration;}
  @override
  void dispose() {timer?.cancel();super.dispose();}

  void toggleTimer() {
    if (playing) { timer?.cancel(); setState(() => playing = false); return; }
    if (remaining == 0) setState(() => remaining = duration);
    setState(() => playing = true);
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {timer.cancel();return;}
      if (remaining <= 1) {
        timer.cancel();
        setState(() {remaining = 0; playing = false;});
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('집중 시간이 끝났어요! 완료했다면 판결을 받아보세요.')));
      } else {setState(() => remaining -= 1);}
    });
  }

  Future<void> finish() async {
    if (finishing) return;
    setState(() => finishing = true);
    timer?.cancel();
    final previousRank = widget.store.judgeTitle;
    final wasCompleted = await widget.store.completeMission(widget.selection.task.id, widget.selection.mission.id);
    if (!mounted) return;
    if (!wasCompleted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('이미 완료했거나 존재하지 않는 미션입니다.')));
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    final promoted = previousRank != widget.store.judgeTitle;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => VerdictScreen(
          store: widget.store,
          missionTitle: widget.selection.mission.title,
          promotedFrom: promoted ? previousRank : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selection = widget.selection;
    final timeLabel = '${(remaining ~/ 60).toString().padLeft(2, '0')}:${(remaining % 60).toString().padLeft(2, '0')}';
    return Scaffold(
      appBar: AppBar(title: const Text('오늘의 미션')),
      body: SafeArea(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
        const SizedBox(height: 5),
        Text(selection.task.title, textAlign: TextAlign.center, style: const TextStyle(color: MiColors.muted)),
        const SizedBox(height: 14),
        MiCard(color: MiColors.lavenderPale, child: Row(children: [const Icon(Icons.description_outlined, color: MiColors.lavender, size: 34), const SizedBox(width: 10), Expanded(child: Text(selection.mission.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)))])),
        const SizedBox(height: 35),
        const Text('딱 한 단계만 해볼까요?', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 19, color: MiColors.plum)),
        const Spacer(),
        SizedBox(width: 230, height: 230, child: Stack(alignment: Alignment.center, children: [
          SizedBox(width: 215, height: 215, child: CircularProgressIndicator(value: duration == 0 ? 1 : 1 - remaining / duration, strokeWidth: 12, strokeCap: StrokeCap.round, color: MiColors.lavender, backgroundColor: MiColors.lavenderSoft)),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text(timeLabel, style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: MiColors.plum)),
            IconButton(iconSize: 48, onPressed: toggleTimer, icon: Icon(playing ? Icons.pause_circle_filled : Icons.play_circle_fill, color: MiColors.lavender)),
          ]),
        ])),
        const Spacer(),
        PurpleButton(label: finishing ? '판결 준비 중...' : '완료했어요!', onPressed: finishing ? null : finish),
        const SizedBox(height: 12),
        PurpleButton(label: playing ? '잠깐 쉬기' : '타이머 시작 / 이어하기', secondary: true, onPressed: toggleTimer),
      ]))),
    );
  }
}

class VerdictScreen extends StatelessWidget {
  const VerdictScreen({super.key, required this.store, required this.missionTitle, this.promotedFrom});
  final MiRoomStore store;
  final String missionTitle;
  final String? promotedFrom;

  void home(BuildContext context, int tab) {
    store.setTab(tab);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('오늘의 판결'), automaticallyImplyLeading: false),
    // 판결/승진 카드가 늘어나도 화면 밖으로 넘치지 않도록 스크롤 지원
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
      const SizedBox(height: 16),
      const Icon(Icons.gavel_rounded, size: 90, color: MiColors.lavender),
      const SizedBox(height: 16),
      const Text('미션 성공!', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: MiColors.plum)),
      const SizedBox(height: 10),
      Text('“$missionTitle”', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
      const SizedBox(height: 8),
      const Text('시작하고 실천했다는 게 정말 멋져요.\n오늘의 판결은 칭찬입니다! ⚖️', textAlign: TextAlign.center, style: TextStyle(color: MiColors.muted, height: 1.6)),
      const SizedBox(height: 30),
      if (promotedFrom != null) ...[
        MiCard(color: MiColors.lavenderPale, child: Column(children: [
          const Text('🎉 판사님 승진!', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: MiColors.plum)),
          const SizedBox(height: 6),
          Text('$promotedFrom → ${store.judgeTitle}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ])),
        const SizedBox(height: 14),
      ],
      MiCard(child: Column(children: [
        const Text('⭐ +30 경험치', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: MiColors.plum)),
        const SizedBox(height: 12),
        ClipRRect(borderRadius: BorderRadius.circular(12), child: LinearProgressIndicator(value: store.levelProgress / 100, color: MiColors.lavender, backgroundColor: MiColors.lavenderSoft, minHeight: 13)),
        const SizedBox(height: 6),
        Text('Lv.${store.level} ${store.judgeTitle}  ·  ${store.levelProgress}/100 XP', style: const TextStyle(color: MiColors.muted)),
      ])),
      const SizedBox(height: 20),
      PurpleButton(label: store.nextMission == null ? '홈으로 돌아가기' : '다음 미션 진행', onPressed: () {
        final next = store.nextMission;
        if (next == null) { home(context, 0); return; }
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MissionFocusScreen(store: store, selection: next)));
      }),
      const SizedBox(height: 12),
      PurpleButton(label: '판결 기록 보기', secondary: true, onPressed: () => home(context, 2)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
