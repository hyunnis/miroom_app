import 'package:flutter/material.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/ui.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key, required this.store});
  final MiRoomStore store;
  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  int filter = 0;

  @override
  Widget build(BuildContext context) {
    final records = widget.store.records;
    final now = DateTime.now();
    final today = records.where((record) => _sameDate(record.completedAt, now)).toList();
    final monday = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    final thisWeek = records.where((record) => !record.completedAt.isBefore(monday)).toList();
    final selected = filter == 1 ? today : filter == 2 ? thisWeek : records;
    return ListView(padding: const EdgeInsets.all(22), children: [
      const SizedBox(height: 12),
      const Text('판결 기록', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: MiColors.plum)),
      const SizedBox(height: 18),
      Wrap(spacing: 9, children: [0, 1, 2].map((value) => ChoiceChip(label: Text(['전체', '오늘', '이번 주'][value]), selected: filter == value, onSelected: (_) => setState(() => filter = value))).toList()),
      const SizedBox(height: 16),
      MiCard(color: MiColors.lavenderPale, child: Row(children: [
        const Icon(Icons.emoji_events_outlined, size: 37, color: MiColors.lavender),
        const SizedBox(width: 10),
        Expanded(child: Text('이번 주 ${thisWeek.length}개 미션 성공!', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: MiColors.plum))),
      ])),
      const SizedBox(height: 20),
      ...selected.map((record) => Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecordDetailScreen(record: record))), child: MiCard(child: Row(children: [
          const Icon(Icons.task_alt, color: MiColors.lavender, size: 34),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(record.title, style: const TextStyle(fontWeight: FontWeight.w900)),
            Text('${shortDate(record.completedAt)}  ·  ${record.taskTitle}', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: MiColors.muted)),
          ])),
          const Text('+30 XP', style: TextStyle(fontWeight: FontWeight.w900, color: MiColors.lavender)),
          const Icon(Icons.chevron_right, color: MiColors.muted),
        ])))),
      ),
      if (selected.isEmpty) const MiCard(child: Text('아직 판결 기록이 없어요.\n미션 하나를 완료하면 이곳에 남아요!')),
      const SizedBox(height: 22),
      const SectionLabel('최근 7일 성취'),
      const SizedBox(height: 13),
      MiCard(child: SizedBox(height: 120, child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: List.generate(7, (index) {
        final date = DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - index));
        final count = records.where((record) => _sameDate(record.completedAt, date)).length;
        final h = count == 0 ? 8.0 : (count * 18.0 + 12.0).clamp(14.0, 88.0).toDouble();
        return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          Container(width: 24, height: h, decoration: BoxDecoration(color: MiColors.lavender.withOpacity(count == 0 ? .18 : .85), borderRadius: const BorderRadius.vertical(top: Radius.circular(5)))),
          const SizedBox(height: 7),
          Text(['월', '화', '수', '목', '금', '토', '일'][date.weekday - 1], style: const TextStyle(fontSize: 12, color: MiColors.muted)),
        ]);
      })))),
    ]);
  }

  bool _sameDate(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}

class RecordDetailScreen extends StatelessWidget {
  const RecordDetailScreen({super.key, required this.record});
  final JudgmentRecord record;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('판결 상세')),
    body: ListView(padding: const EdgeInsets.all(22), children: [
      const SizedBox(height: 35),
      const Icon(Icons.gavel_rounded, size: 75, color: MiColors.lavender),
      const SizedBox(height: 16),
      const Text('참 잘했어요!', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 27, color: MiColors.plum)),
      const SizedBox(height: 10),
      const Text('오늘의 작은 시작이 내일의 성장이 되었어요.', textAlign: TextAlign.center, style: TextStyle(color: MiColors.muted)),
      const SizedBox(height: 30),
      MiCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const FieldLabel('완료한 미션'),
        Text(record.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        const Divider(height: 29),
        const FieldLabel('과제명'), Text(record.taskTitle),
        const Divider(height: 29),
        const FieldLabel('완료 날짜'), Text(koreanDate(record.completedAt)),
        const Divider(height: 29),
        const FieldLabel('경험치'), Text('+${record.xp} XP', style: const TextStyle(fontWeight: FontWeight.w900, color: MiColors.lavender)),
      ])),
    ]),
  );
}
