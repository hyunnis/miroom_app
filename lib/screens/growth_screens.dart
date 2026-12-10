import 'package:flutter/material.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/ui.dart';

class GrowthTab extends StatelessWidget {
  const GrowthTab({super.key, required this.store});
  final MiRoomStore store;

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(22), children: [
    const SizedBox(height: 12),
    const Text('내 판사', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: MiColors.plum)),
    const SizedBox(height: 18),
    MiCard(child: Column(children: [
      Stack(alignment: Alignment.topCenter, children: [
        ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset('assets/images/judge_hero.png', height: 230, width: double.infinity, fit: BoxFit.cover)),
        if (store.costume != '기본 법복') Padding(padding: const EdgeInsets.only(top: 25), child: Text(store.costume == '보라 리본' ? '🎀' : store.costume == '왕관' ? '👑' : '🎓', style: const TextStyle(fontSize: 65))),
      ]),
      const SizedBox(height: 14),
      Text('Lv.${store.level} ${store.judgeTitle}', style: const TextStyle(fontSize: 22, color: MiColors.plum, fontWeight: FontWeight.w900)),
      Text('현재 꾸미기: ${store.costume}', style: const TextStyle(color: MiColors.muted)),
      const SizedBox(height: 12),
      ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: store.levelProgress / 100, minHeight: 11, color: MiColors.lavender, backgroundColor: MiColors.lavenderSoft)),
      const SizedBox(height: 6),
      Text('${store.levelProgress}/100 XP  ·  총 ${store.totalXp} XP', style: const TextStyle(color: MiColors.muted)),
      const SizedBox(height: 9),
      Text(
        store.nextJudgeTitle == null
            ? '👑 최고 직급 대법원장 달성!'
            : '다음 승진: ${store.nextJudgeTitle} · ${store.xpUntilNextRank} XP 남음',
        style: const TextStyle(color: MiColors.plum, fontWeight: FontWeight.w800),
        textAlign: TextAlign.center,
      ),
    ])),
    const SizedBox(height: 16),
    PurpleButton(label: '판사 꾸미기', icon: Icons.brush_outlined, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CostumeScreen(store: store)))),
    const SizedBox(height: 18),
    MiCard(color: MiColors.lavenderPale, child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('⚖️ 판사 승진·보상 기준', style: TextStyle(color: MiColors.plum, fontWeight: FontWeight.w900, fontSize: 17)),
        const SizedBox(height: 9),
        const Text('· 미션 완료를 직접 확인하면 +30 XP', style: TextStyle(fontSize: 13)),
        const Text('· 완료를 취소하면 해당 보상도 취소', style: TextStyle(fontSize: 13)),
        const Text('· 누적 100 XP마다 레벨 1 상승', style: TextStyle(fontSize: 13)),
        const Text('· Lv.6부터 직급은 대법원장 유지', style: TextStyle(fontSize: 13)),
        const SizedBox(height: 8),
        const Text('꾸미기 보상: 60 XP 보라 리본 · 120 XP 판사 모자 · 200 XP 왕관',
          style: TextStyle(fontSize: 12, color: MiColors.muted)),
      ],
    )),
    const SizedBox(height: 20),
    const SectionLabel('성장 기록'),
    const SizedBox(height: 10),
    MiCard(child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
      _GrowthStat(label: '완료 미션', value: '${store.completedMissions}개', icon: Icons.check_circle_outline),
      _GrowthStat(label: '획득 경험치', value: '${store.totalXp} XP', icon: Icons.star_outline),
    ])),
  ]);
}

class _GrowthStat extends StatelessWidget {
  const _GrowthStat({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Column(children: [
    Icon(icon, color: MiColors.lavender, size: 31),
    const SizedBox(height: 8),
    Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19, color: MiColors.plum)),
    Text(label, style: const TextStyle(fontSize: 12, color: MiColors.muted)),
  ]);
}

class CostumeScreen extends StatefulWidget {
  const CostumeScreen({super.key, required this.store});
  final MiRoomStore store;
  @override
  State<CostumeScreen> createState() => _CostumeScreenState();
}

class _CostumeScreenState extends State<CostumeScreen> {
  late String selection;
  final options = const [
    ('기본 법복', '⚖️', 0),
    ('보라 리본', '🎀', 60),
    ('판사 모자', '🎓', 120),
    ('왕관', '👑', 200),
  ];
  @override
  void initState() {super.initState();selection = widget.store.costume;}

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('판사 꾸미기')),
    body: SafeArea(child: Padding(padding: const EdgeInsets.all(22), child: Column(children: [
      MiCard(color: MiColors.lavenderPale, child: Column(children: [
        const Icon(Icons.pets_rounded, color: MiColors.lavender, size: 66),
        const SizedBox(height: 5),
        Text(selection == '기본 법복' ? '⚖️' : selection == '보라 리본' ? '🎀' : selection == '판사 모자' ? '🎓' : '👑', style: const TextStyle(fontSize: 50)),
        Text(selection, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: MiColors.plum)),
        const Text('아이템 미리보기', style: TextStyle(color: MiColors.muted, fontSize: 12)),
      ])),
      const SizedBox(height: 25),
      const Align(alignment: Alignment.centerLeft, child: Text('획득한 아이템', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: MiColors.plum))),
      const SizedBox(height: 13),
      Expanded(child: GridView.builder(
        itemCount: options.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.3),
        itemBuilder: (context, index) {
          final item = options[index];
          final locked = widget.store.totalXp < item.$3;
          final selected = selection == item.$1;
          return InkWell(
            onTap: locked ? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${item.$3} XP를 모으면 해금돼요!'))) : () => setState(() => selection = item.$1),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: BoxDecoration(color: selected ? MiColors.lavenderSoft : Colors.white, border: Border.all(color: selected ? MiColors.lavender : MiColors.border, width: selected ? 2 : 1), borderRadius: BorderRadius.circular(20)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(locked ? '🔒' : item.$2, style: const TextStyle(fontSize: 37)),
                const SizedBox(height: 5),
                Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(locked ? '${item.$3} XP 필요' : selected ? '선택됨' : '사용 가능', style: const TextStyle(color: MiColors.muted, fontSize: 11)),
              ]),
            ),
          );
        },
      )),
      PurpleButton(label: '적용하기', onPressed: () async {
        await widget.store.setCostume(selection);
        if (context.mounted) Navigator.pop(context);
      }),
    ]))),
  );
}
