import 'dart:async';
import 'package:flutter/material.dart';
import '../miroom_verdict_v40.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'reschedule_encouragement_screen.dart';

// 과제의 종류에 따라 실행 가능한 5~20분 단위의 시작 행동을 제안합니다.
// 사용자에게 강제하지 않으며, 다음 화면에서 모두 편집·삭제·재정렬할 수 있습니다.
const Map<String, List<String>> miRoomPresets = {
  '레포트': ['자료 파일 열기', '주제와 요구사항 확인하기', '목차 3개 적기', '첫 문단 5줄 쓰기'],
  '시험공부': ['시험 범위 열어보기', '오늘 공부할 단원 1개 고르기', '핵심 개념 3개 정리하기', '연습문제 2개 풀기'],
  '발표 준비': ['발표 주제 한 문장 쓰기', '목차 3개 만들기', '슬라이드 첫 장 만들기', '1분 말로 연습하기'],
  '기타': ['필요한 자료 준비하기', '가장 쉬운 부분 5분 시작하기', '진행한 내용 한 줄 기록하기'],
};

bool miRoomIsOverdue(StudyTask task) {
  if (task.isCompleted || task.dueAt == null) return false;
  final today = DateTime.now();
  return DateTime(task.dueAt!.year, task.dueAt!.month, task.dueAt!.day)
      .isBefore(DateTime(today.year, today.month, today.day));
}

/// 저장된 과제 취소와 작성 중 취소에 공통으로 사용하는 확인 팝업입니다.
/// 사용자 확인 전에는 과제 데이터를 수정하지 않습니다.
Future<bool> showMiRoomCancelTaskDialog(
  BuildContext context, {
  required String taskTitle,
  required bool isSaved,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: const Text('정말 과제를 취소하시겠습니까?'),
      content: Text(isSaved
          ? '“$taskTitle” 과제와 미션이 목록에서 사라져요.\n'
            '이미 완료한 판결 기록과 경험치는 유지됩니다.\n'
            '과제 취소는 되돌릴 수 없어요.'
          : '“$taskTitle” 과제의 작성 중인 내용이 사라져요.\n'
            '저장하지 않은 정보는 복구할 수 없어요.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('계속하기'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFB94A59),
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('과제 취소하기'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}


enum MiRoomTaskFilter { all, overdue, ongoing, completed }

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({
    super.key,
    required this.store,
    this.initialFilter = MiRoomTaskFilter.all,
  });
  final MiRoomStore store;
  final MiRoomTaskFilter initialFilter;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  late MiRoomTaskFilter _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
  }

  bool _matchesFilter(StudyTask task) => switch (_filter) {
    MiRoomTaskFilter.all => true,
    MiRoomTaskFilter.overdue => miRoomIsOverdue(task),
    MiRoomTaskFilter.ongoing => !task.isCompleted && !miRoomIsOverdue(task),
    MiRoomTaskFilter.completed => task.isCompleted,
  };

  Widget _filterChip(MiRoomTaskFilter value, String label, int count) {
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: ChoiceChip(
        label: Text('$label $count'),
        selected: _filter == value,
        onSelected: (_) => setState(() => _filter = value),
        selectedColor: MiColors.lavenderSoft,
        labelStyle: TextStyle(
          color: _filter == value ? MiColors.plum : MiColors.muted,
          fontWeight: _filter == value ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('내 과제 목록')),
    body: AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final all = widget.store.tasks;
        final overdue = all.where(miRoomIsOverdue).length;
        final completed = all.where((task) => task.isCompleted).length;
        final visible = all.where(_matchesFilter).toList();
        if (_filter == MiRoomTaskFilter.overdue) {
          visible.sort((a, b) => a.dueAt!.compareTo(b.dueAt!));
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
          children: [
            const SectionLabel('작은 시작을 모아봐요 🌱'),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                _filterChip(MiRoomTaskFilter.all, '전체', all.length),
                _filterChip(MiRoomTaskFilter.overdue, '마감 지남', overdue),
                _filterChip(MiRoomTaskFilter.ongoing, '진행 중', all.length - overdue - completed),
                _filterChip(MiRoomTaskFilter.completed, '전체 완료', completed),
              ]),
            ),
            const SizedBox(height: 14),
            if (visible.isEmpty)
              MiCard(color: MiColors.lavenderPale, child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  _filter == MiRoomTaskFilter.overdue
                    ? '마감이 지난 미완료 과제가 없어요! 🎉'
                    : _filter == MiRoomTaskFilter.completed
                      ? '아직 완료한 과제가 없어요. 작은 단계부터 시작해봐요!'
                      : _filter == MiRoomTaskFilter.ongoing
                        ? '진행 중인 과제가 없어요.'
                        : '아직 과제가 없어요. 첫 과제를 등록해보세요!',
                  style: const TextStyle(color: MiColors.plum),
                ),
              )),
            for (final task in visible)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => TaskDetailScreen(store: widget.store, taskId: task.id),
                  )),
                  child: MiCard(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(child: Text(task.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16))),
                        const SizedBox(width: 7),
                        if (miRoomIsOverdue(task))
                          const Text('마감 지남', style: TextStyle(
                            fontSize: 11, color: Color(0xFFC05D37), fontWeight: FontWeight.w800)),
                        if (task.isCompleted)
                          const Text('전체 완료', style: TextStyle(
                            fontSize: 11, color: MiColors.lavender, fontWeight: FontWeight.w800)),
                      ]),
                      const SizedBox(height: 8),
                      Text('${task.type} · ${task.completedCount}/${task.missions.length}개 완료',
                        style: const TextStyle(color: MiColors.muted, fontSize: 12)),
                      if (task.dueAt != null) ...[
                        const SizedBox(height: 3),
                        Text('마감 ${shortDate(task.dueAt!)}',
                          style: TextStyle(
                            color: miRoomIsOverdue(task)
                              ? const Color(0xFFC05D37) : MiColors.muted,
                            fontSize: 12,
                          )),
                      ],
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: task.missions.isEmpty
                            ? 0 : task.completedCount / task.missions.length,
                          minHeight: 7,
                          backgroundColor: MiColors.lavenderSoft,
                          color: MiColors.lavender,
                        ),
                      ),
                    ],
                  )),
                ),
              ),
            const SizedBox(height: 9),
            PurpleButton(
              label: '새 과제 등록하기',
              icon: Icons.add,
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => TaskCreateScreen(store: widget.store),
              )),
            ),
          ],
        );
      },
    ),
  );
}

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.store, required this.taskId});
  final MiRoomStore store;
  final String taskId;

  Future<void> _confirmCancelTask(BuildContext context, StudyTask task) async {
    final confirmed = await showMiRoomCancelTaskDialog(
      context,
      taskTitle: task.title,
      isSaved: true,
    );
    if (!confirmed || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final removed = await store.cancelTask(task.id);
    if (!context.mounted) return;
    if (removed) {
      navigator.pop();
      messenger.showSnackBar(const SnackBar(
        content: Text('과제를 취소했어요. 이전 판결 기록과 경험치는 유지돼요.'),
      ));
    }
  }

  Future<void> _pickDate(BuildContext context, StudyTask task, {bool tomorrow = false}) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrowDate = today.add(const Duration(days: 1));
    final savedDate = task.dueAt;
    final initial = savedDate != null && !savedDate.isBefore(today)
      ? savedDate : today;
    final picked = tomorrow
        ? tomorrowDate
        : await showDatePicker(
            context: context,
            initialDate: initial,
            firstDate: today,
            lastDate: DateTime(now.year + 10),
          );
    if (picked == null) return;
    final ok = await store.rescheduleTask(task.id, picked);
    if (!context.mounted) return;
    // MIROOM_RESCHEDULE_ENCOURAGEMENT_V44: only for the tomorrow shortcut.
    if (ok && tomorrow) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => RescheduleEncouragementScreen(
            store: store,
            task: task,
            newDueDate: picked,
          ),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? '마감일을 ${shortDate(picked)}로 변경했어요. 미션은 그대로예요!' : '날짜를 변경할 수 없어요.'),
    ));
  }

  List<String> _suggestSmallSteps(String title) {
    if (title.contains('집중')) {
      return ['집중 준비하기', '5분 진행하기', '남은 시간 이어서 하기'];
    }
    if (title.contains('레포트') || title.contains('작성')) {
      return ['작성할 내용 확인하기', '5분만 작성하기', '작성한 부분 읽어보기'];
    }
    if (title.contains('자료')) {
      return ['자료 위치 찾기', '자료 열어보기', '필요한 부분 확인하기'];
    }
    return ['필요한 것 준비하기', '5분만 시작하기', '진행한 내용 확인하기'];
  }

  // 편집 팝업은 별도 StatefulWidget으로 관리해 TextEditingController를
  // DialogRoute가 완전히 제거될 때 정리합니다.
  // 화면이 닫히는 중 store.notifyListeners()로 상위 위젯이 갱신되지 않도록
  // DialogRoute.completed를 기다린 후 저장합니다.
  Future<void> _splitMission(BuildContext context, StudyTask task, SmallMission mission) async {
    if (mission.done || mission.substeps.any((step) => step.done)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('이미 완료한 단계가 있어요. 완료 체크를 해제한 뒤 수정해 주세요.'),
      ));
      return;
    }

    final existing = mission.substeps.isEmpty
        ? _suggestSmallSteps(mission.title)
        : mission.substeps.map((step) => step.title).toList();

    final dialogRoute = DialogRoute<List<String>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _MiRoomSubstepEditorDialog(
        missionTitle: mission.title,
        initialSteps: existing,
        isEditing: mission.substeps.isNotEmpty,
      ),
    );
    final newTitles = await Navigator.of(context).push<List<String>>(dialogRoute);

    // Navigator.pop은 팝업 사라짐 애니메이션보다 먼저 완료됩니다.
    // 내부 TextField가 트리에 남아 있는 동안 store 갱신을 피합니다.
    await dialogRoute.completed;
    if (!context.mounted || newTitles == null) return;

    final ok = await store.splitIncompleteMission(task.id, mission.id, newTitles);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
      ok ? '기존 미션 안에 작은 단계가 생겼어요! 🐱' : '2~5개의 단계를 입력해 주세요. (완료한 단계는 수정 불가)',
    )));
  }

  Future<void> _toggleDetailSubstep(
    BuildContext context, StudyTask task, SmallMission mission, MissionSubstep step,
  ) async {
    final before = mission.done;
    final previousRank = store.judgeTitle;
    final changed = await store.toggleMissionSubstep(task.id, mission.id, step.id);
    if (!context.mounted || !changed) return;
    if (!before && mission.done) {
      await showMiRoomMissionSuccessDialog(
        context, missionTitle: mission.title,
        isTaskComplete: task.isCompleted,
        promotedFrom: previousRank != store.judgeTitle ? previousRank : null,
        promotedTo: store.judgeTitle,
      );
    }
  }

  Widget _smallStepRadio(bool done) => Container(
    width: 25, height: 25,
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
      border: Border.all(color: const Color(0xFF28232D), width: 1.6),
    ),
    child: done
      ? const DecoratedBox(decoration: BoxDecoration(
          color: Color(0xFF9D73DD), shape: BoxShape.circle))
      : null,
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: store, builder: (context, _) {
    final matches = store.tasks.where((task) => task.id == taskId);
    if (matches.isEmpty) return const Scaffold(body: Center(child: Text('과제를 찾을 수 없어요.')));
    final task = matches.first;
    final editableMissions = task.missions.where((mission) =>
      !mission.done && mission.substeps.every((step) => !step.done)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('과제 상세')),
      body: ListView(padding: const EdgeInsets.all(22), children: [
        Text(task.title, style: const TextStyle(color: MiColors.plum, fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text('${task.type} · ${task.completedCount}/${task.missions.length}개 완료${task.dueAt == null ? '' : ' · 마감 ${shortDate(task.dueAt!)}'}', style: const TextStyle(color: MiColors.muted)),
        if (task.note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 15), child: Text(task.note)),
        const SizedBox(height: 12),
        ClipRRect(borderRadius: BorderRadius.circular(12), child: LinearProgressIndicator(
          value: task.missions.isEmpty ? 0 : task.completedCount / task.missions.length,
          minHeight: 10, color: MiColors.lavender, backgroundColor: MiColors.lavenderSoft,
        )),
        // MIROOM_VERDICT_V40_TASKS: 판결은 과제 진행 상황을 설명하는 카드입니다.
        const SizedBox(height: 14),
        MiRoomVerdictCard(task: task),
        if (!task.isCompleted) ...[
          const SizedBox(height: 16),
          MiCard(color: miRoomIsOverdue(task) ? const Color(0xFFFFF2E8) : MiColors.lavenderPale,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(miRoomIsOverdue(task) ? '아직 끝나지 않아도 괜찮아요! 🐱' : '내 페이스대로 조금씩 해봐요',
                style: const TextStyle(color: MiColors.plum, fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 7),
              Text(miRoomIsOverdue(task) ? '마감일이 지났어요. 미완료 상태는 그대로 두고 일정을 조정할 수 있어요.' : '일정을 조절하거나 부담스러운 미션을 더 작게 나눌 수 있어요.',
                style: const TextStyle(color: MiColors.muted, fontSize: 13)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 4, children: [
                OutlinedButton(
                  onPressed: () => _pickDate(context, task, tomorrow: true),
                  child: const Text('내일로 이월'),
                ),
                OutlinedButton(
                  onPressed: () => _pickDate(context, task),
                  child: const Text('날짜 변경'),
                ),
                if (editableMissions.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () => _splitMission(context, task, editableMissions.first),
                    icon: const Icon(Icons.account_tree_outlined, size: 16),
                    label: const Text('남은 미션 작게 나누기'),
                  ),
              ]),
            ]),
          ),
        ],
        const SizedBox(height: 25),
        const SectionLabel('단계별 미션'),
        const SizedBox(height: 12),
        ...task.missions.asMap().entries.map((entry) {
          final mission = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: MiCard(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 39, height: 39,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: MiColors.lavenderSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('${entry.key + 1}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900, color: MiColors.plum)),
                  ),
                  const SizedBox(width: 11),
                  Expanded(child: InkWell(
                    onTap: mission.done ? null : () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => MissionFocusScreen(
                        store: store, selection: MissionSelection(task, mission)))),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(mission.title, style: TextStyle(
                          fontWeight: FontWeight.w800,
                          decoration: mission.done ? TextDecoration.lineThrough : null)),
                        const SizedBox(height: 4),
                        Text(mission.substeps.isEmpty
                          ? '${mission.minutes}분'
                          : '${mission.minutes}분 · 작은 단계 ${mission.doneSubstepCount}/${mission.substeps.length}',
                          style: const TextStyle(color: MiColors.muted, fontSize: 12)),
                      ],
                    ),
                  )),
                  if (!mission.done) IconButton(
                    tooltip: mission.substeps.isEmpty ? '미션 더 작게 나누기' : '작은 단계 편집',
                    icon: const Icon(Icons.account_tree_outlined, color: MiColors.lavender),
                    onPressed: () => _splitMission(context, task, mission),
                  ),
                  Icon(mission.done ? Icons.check_circle : Icons.chevron_right,
                    color: MiColors.lavender),
                ]),
                if (mission.substeps.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  for (var index = 0; index < mission.substeps.length; index++)
                    Builder(builder: (context) {
                      final step = mission.substeps[index];
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _toggleDetailSubstep(context, task, mission, step),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Row(children: [
                            const SizedBox(width: 48),
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${entry.key + 1}-${index + 1}  ${step.title}',
                                  style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600,
                                    decoration: step.done ? TextDecoration.lineThrough : null,
                                    color: step.done ? MiColors.muted : MiColors.plum)),
                              ],
                            )),
                            _smallStepRadio(step.done),
                            const SizedBox(width: 7),
                          ]),
                        ),
                      );
                    }),
                ],
              ],
            )),
          );
        }),
        const SizedBox(height: 24),
        Center(child: TextButton.icon(
          onPressed: () => _confirmCancelTask(context, task),
          icon: const Icon(Icons.delete_outline, color: Color(0xFFB94A59)),
          label: const Text('과제 취소하기', style: TextStyle(color: Color(0xFFB94A59))),
        )),
        const SizedBox(height: 14),
      ]),
    );
  });
}

/// 작은 단계 편집 화면. 입력 컨트롤러의 생명주기는 팝업 화면과 동일합니다.
class _MiRoomSubstepEditorDialog extends StatefulWidget {
  const _MiRoomSubstepEditorDialog({
    required this.missionTitle,
    required this.initialSteps,
    required this.isEditing,
  });

  final String missionTitle;
  final List<String> initialSteps;
  final bool isEditing;

  @override
  State<_MiRoomSubstepEditorDialog> createState() => _MiRoomSubstepEditorDialogState();
}

class _MiRoomSubstepEditorDialogState extends State<_MiRoomSubstepEditorDialog> {
  late final List<TextEditingController> _activeControllers;
  late final List<TextEditingController> _ownedControllers;
  String? _validationMessage;

  @override
  void initState() {
    super.initState();
    _activeControllers = widget.initialSteps
        .map((value) => TextEditingController(text: value)).toList();
    _ownedControllers = List<TextEditingController>.of(_activeControllers);
  }

  @override
  void dispose() {
    for (final controller in _ownedControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addStep() {
    if (_activeControllers.length >= 5) return;
    final controller = TextEditingController();
    _ownedControllers.add(controller);
    setState(() {
      _activeControllers.add(controller);
      _validationMessage = null;
    });
  }

  void _removeStep(TextEditingController controller) {
    if (_activeControllers.length <= 2) return;
    // TextField가 화면에서 제거되기 전에는 컨트롤러를 dispose하지 않습니다.
    setState(() {
      _activeControllers.remove(controller);
      _validationMessage = null;
    });
  }

  void _saveSteps() {
    final titles = _activeControllers
        .map((controller) => controller.text.trim())
        .where((title) => title.isNotEmpty)
        .toList();
    if (titles.length < 2 || titles.length > 5) {
      setState(() => _validationMessage = '작은 단계를 2~5개 입력해 주세요.');
      return;
    }
    Navigator.of(context).pop<List<String>>(titles);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.isEditing ? '작은 단계 수정하기' : '미션을 작게 나눠볼까요?'),
    content: SizedBox(
      width: 380,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('원래 미션: ${widget.missionTitle}',
              style: const TextStyle(fontWeight: FontWeight.w700, color: MiColors.plum)),
            const SizedBox(height: 8),
            const Text('원래 미션은 유지되고, 아래에 작은 단계가 들어가요.',
              style: TextStyle(fontSize: 12, color: MiColors.muted)),
            const SizedBox(height: 14),
            for (var i = 0; i < _activeControllers.length; i++)
              Padding(
                key: ObjectKey(_activeControllers[i]),
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  Text('${i + 1}.', style: const TextStyle(color: MiColors.lavender)),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(
                    controller: _activeControllers[i],
                    maxLength: 40,
                    decoration: const InputDecoration(
                      hintText: '작은 행동 입력', counterText: '', isDense: true,
                    ),
                  )),
                  if (_activeControllers.length > 2)
                    IconButton(
                      tooltip: '이 단계 삭제',
                      onPressed: () => _removeStep(_activeControllers[i]),
                      icon: const Icon(Icons.close, size: 19),
                    ),
                ]),
              ),
            if (_activeControllers.length < 5)
              TextButton.icon(
                onPressed: _addStep,
                icon: const Icon(Icons.add),
                label: const Text('작은 단계 추가'),
              ),
            if (_validationMessage != null) ...[
              const SizedBox(height: 8),
              Text(_validationMessage!, style: const TextStyle(color: Colors.red, fontSize: 12)),
            ],
            const SizedBox(height: 10),
            const Text('2~5개까지 등록할 수 있어요. 모든 단계를 완료하면 +30 XP!',
              style: TextStyle(fontSize: 12, color: MiColors.muted)),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop<List<String>>(),
        child: const Text('돌아가기'),
      ),
      FilledButton(
        onPressed: _saveSteps,
        child: const Text('단계 저장'),
      ),
    ],
  );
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
  String preset = '기타';

  @override
  void dispose() { title.dispose(); note.dispose(); super.dispose(); }

  Future<void> _cancelCreating() async {
    final confirmed = await showMiRoomCancelTaskDialog(
      context,
      taskTitle: title.text.trim().isEmpty ? '새 과제' : title.text.trim(),
      isSaved: false,
    );
    if (!mounted || !confirmed) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('새 과제 등록')),
    body: SafeArea(child: Padding(padding: const EdgeInsets.all(22), child: Column(children: [
      Expanded(child: ListView(children: [
        const SectionLabel('무슨 일을 시작해볼까요?'),
        const SizedBox(height: 22),
        const FieldLabel('과제명 *'),
        TextField(controller: title, maxLength: 40, decoration: const InputDecoration(hintText: '예: 전공 레포트 작성하기')),
        const SizedBox(height: 12),
        const FieldLabel('과제 유형 *'),
        Wrap(spacing: 8, runSpacing: 8, children: miRoomPresets.keys.map((value) =>
          ChoiceChip(label: Text(value), selected: preset == value,
            onSelected: (_) => setState(() => preset = value))).toList()),
        const SizedBox(height: 10),
        MiCard(color: MiColors.lavenderPale, child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('이런 작은 단계부터 시작해요!', style: TextStyle(color: MiColors.plum, fontWeight: FontWeight.w900)),
            const SizedBox(height: 7),
            ...miRoomPresets[preset]!.take(3).map((text) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text('· $text', style: const TextStyle(fontSize: 13, color: MiColors.muted)),
            )),
            const SizedBox(height: 5),
            const Text('다음 화면에서 모두 수정할 수 있어요.', style: TextStyle(fontSize: 12, color: MiColors.muted)),
          ],
        )),
        const SizedBox(height: 16),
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
        Navigator.push(context, MaterialPageRoute(builder: (_) => MissionEditorScreen(store: widget.store, taskTitle: title.text.trim(), dueAt: dueAt, note: note.text.trim(), minutes: minutes, preset: preset)));
      }),
      const SizedBox(height: 10),
      TextButton(
        onPressed: _cancelCreating,
        child: const Text('등록 취소'),
      ),
    ]))),
  );
}

class MissionEditorScreen extends StatefulWidget {
  const MissionEditorScreen({super.key, required this.store, required this.taskTitle, required this.dueAt, required this.note, required this.minutes, this.preset = '기타'});
  final MiRoomStore store;
  final String taskTitle;
  final DateTime? dueAt;
  final String note;
  final int minutes;
  final String preset;
  @override
  State<MissionEditorScreen> createState() => _MissionEditorScreenState();
}

class _MissionEditorScreenState extends State<MissionEditorScreen> {
  late final List<TextEditingController> controllers;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    controllers = (miRoomPresets[widget.preset] ?? miRoomPresets['기타']!)
        .map((value) => TextEditingController(text: value)).toList();
  }

  @override
  void dispose() {for (final controller in controllers) { controller.dispose(); } super.dispose();}

  Future<void> _cancelCreating() async {
    final confirmed = await showMiRoomCancelTaskDialog(
      context,
      taskTitle: widget.taskTitle,
      isSaved: false,
    );
    if (!mounted || !confirmed) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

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
      type: widget.preset,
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
      const Align(alignment: Alignment.centerLeft, child: Text('각 미션은 구체적인 행동 1개로 적어주세요.\n추천 내용을 수정하거나 순서를 바꿀 수 있어요!', style: TextStyle(color: MiColors.muted))),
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
      const SizedBox(height: 10),
      TextButton(
        onPressed: saving ? null : _cancelCreating,
        child: const Text('등록 취소'),
      ),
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
    final unfinishedSteps = widget.selection.mission.substeps
        .where((step) => !step.done).length;
    if (unfinishedSteps > 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
        '작은 단계 $unfinishedSteps개가 남았어요. 하나씩 체크해봐요!')));
      return;
    }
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
          isTaskComplete: widget.selection.task.isCompleted,
          promotedFrom: promoted ? previousRank : null,
        ),
      ),
    );
  }

  Future<void> _toggleFocusStep(MissionSubstep step) async {
    final selection = widget.selection;
    final wasDone = selection.mission.done;
    final previousRank = widget.store.judgeTitle;
    final changed = await widget.store.toggleMissionSubstep(
      selection.task.id, selection.mission.id, step.id);
    if (!mounted || !changed) return;
    if (!wasDone && selection.mission.done) {
      timer?.cancel();
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => VerdictScreen(
        store: widget.store,
        missionTitle: selection.mission.title,
        isTaskComplete: selection.task.isCompleted,
        promotedFrom: previousRank != widget.store.judgeTitle ? previousRank : null,
      )));
    }
  }

  @override
  Widget build(BuildContext context) {
    final selection = widget.selection;
    final timeLabel = '${(remaining ~/ 60).toString().padLeft(2, '0')}:${(remaining % 60).toString().padLeft(2, '0')}';
    return Scaffold(
      appBar: AppBar(title: const Text('오늘의 미션')),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
        const SizedBox(height: 5),
        Text(selection.task.title, textAlign: TextAlign.center, style: const TextStyle(color: MiColors.muted)),
        const SizedBox(height: 14),
        MiCard(color: MiColors.lavenderPale, child: Row(children: [const Icon(Icons.description_outlined, color: MiColors.lavender, size: 34), const SizedBox(width: 10), Expanded(child: Text(selection.mission.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)))])),
        if (selection.mission.substeps.isNotEmpty) ...[
          const SizedBox(height: 15),
          AnimatedBuilder(
            animation: widget.store,
            builder: (context, _) => MiCard(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('작은 단계 ${selection.mission.doneSubstepCount}/${selection.mission.substeps.length}',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: MiColors.plum)),
                const SizedBox(height: 8),
                for (var i = 0; i < selection.mission.substeps.length; i++)
                  InkWell(
                    onTap: () => _toggleFocusStep(selection.mission.substeps[i]),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: Row(children: [
                        Container(
                          width: 24, height: 24, padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle, color: Colors.white,
                            border: Border.all(color: const Color(0xFF28232D), width: 1.5),
                          ),
                          child: selection.mission.substeps[i].done
                            ? const DecoratedBox(decoration: BoxDecoration(
                                shape: BoxShape.circle, color: Color(0xFF9D73DD)))
                            : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(selection.mission.substeps[i].title,
                          style: TextStyle(
                            decoration: selection.mission.substeps[i].done
                              ? TextDecoration.lineThrough : null))),
                      ]),
                    ),
                  ),
              ],
            )),
          ),
        ],
        const SizedBox(height: 35),
        const Text('딱 한 단계만 해볼까요?', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 19, color: MiColors.plum)),
        const SizedBox(height: 10),
        const Text('완료 기준: 위에 적힌 행동을 실제로 수행했을 때\n직접 완료 버튼을 눌러주세요.\n타이머만 끝나면 자동 완료되지는 않아요.',
          textAlign: TextAlign.center, style: TextStyle(color: MiColors.muted, fontSize: 12, height: 1.5)),
        const SizedBox(height: 22),
        SizedBox(width: 230, height: 230, child: Stack(alignment: Alignment.center, children: [
          SizedBox(width: 215, height: 215, child: CircularProgressIndicator(value: duration == 0 ? 1 : 1 - remaining / duration, strokeWidth: 12, strokeCap: StrokeCap.round, color: MiColors.lavender, backgroundColor: MiColors.lavenderSoft)),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text(timeLabel, style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: MiColors.plum)),
            IconButton(iconSize: 48, onPressed: toggleTimer, icon: Icon(playing ? Icons.pause_circle_filled : Icons.play_circle_fill, color: MiColors.lavender)),
          ]),
        ])),
        const SizedBox(height: 22),
        PurpleButton(label: finishing ? '판결 준비 중...' : '완료했어요!', onPressed: finishing ? null : finish),
        const SizedBox(height: 12),
        PurpleButton(label: playing ? '잠깐 쉬기' : '타이머 시작 / 이어하기', secondary: true, onPressed: toggleTimer),
      ])),
    );
  }
}

class VerdictScreen extends StatelessWidget {
  const VerdictScreen({super.key, required this.store, required this.missionTitle, this.promotedFrom, this.isTaskComplete = false});
  final MiRoomStore store;
  final String missionTitle;
  final String? promotedFrom;
  final bool isTaskComplete;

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
      const MiRoomSuccessCat(width: 340, height: 210),
      const SizedBox(height: 10),
      Text(isTaskComplete ? '전체 완료! 🎉' : '미션 성공!',
        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: MiColors.plum)),
      const SizedBox(height: 10),
      Text('“$missionTitle”', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
      const SizedBox(height: 8),
      Text(isTaskComplete
        ? '과제의 모든 미션을 완료했어요!\n오늘의 판결은 전체 완료 · 미션 성공 판결입니다. ⚖️'
        : '한 단계를 실제로 마쳤다는 것만으로 충분히 멋져요!\n오늘의 판결은 긍정적 실천 판결입니다. ⚖️',
        textAlign: TextAlign.center, style: const TextStyle(color: MiColors.muted, height: 1.6)),
      const SizedBox(height: 12),
      const Text('판결 기준: 사용자가 수행을 직접 확인한 미션 1개 = +30 XP\n100 XP 누적마다 레벨이 1 상승해요.',
        textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: MiColors.muted)),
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

// 미션 성공 시 판사냥이 원본 GIF를 있는 그대로 재생합니다.
// 고양이 전체에 Transform.translate/rotate를 적용하지 않습니다.
// GIF에 손/망치만 움직이는 프레임이 있다면 해당 부분만 움직입니다.
class MiRoomSuccessCat extends StatelessWidget {
  const MiRoomSuccessCat({super.key, this.width = 320, this.height = 195});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: width,
          height: height,
          child: Image.asset(
            'assets/images/Happy_cat.gif',
            width: width,
            height: height,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            errorBuilder: (_, error, stackTrace) => const Center(
              child: Icon(Icons.pets, size: 90, color: MiColors.lavender),
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          '땅! 땅! 땅!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: MiColors.lavender,
          ),
        ),
      ],
    );
  }
}

// 홈 화면의 원형 버튼으로 바로 완료했을 때도 성공 축하를 보여줍니다.
// MIROOM_COMPLETE_LABEL_V42: 화면 표시만 변경합니다. XP·판결 데이터는 변경하지 않습니다.
Future<void> showMiRoomMissionSuccessDialog(
  BuildContext context, {
  required String missionTitle,
  bool isTaskComplete = false,
  String? promotedFrom,
  String? promotedTo,
}) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(isTaskComplete ? '🎉 전체 완료!' : '⚖️ 미션 성공!', textAlign: TextAlign.center),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiRoomSuccessCat(width: 265, height: 160),
            const SizedBox(height: 8),
            Text(
              '“$missionTitle”',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              '잘했어요! +30 XP를 받았어요 💜',
              textAlign: TextAlign.center,
              style: TextStyle(color: MiColors.plum, fontWeight: FontWeight.w700),
            ),
            if (promotedFrom != null && promotedTo != null) ...[
              const SizedBox(height: 10),
              Text(
                '🎉 승진! $promotedFrom → $promotedTo',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('확인'),
        ),
      ],
    ),
  );
}
