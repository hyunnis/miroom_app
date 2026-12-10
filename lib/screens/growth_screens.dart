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
      JudgeOutfitPreview(costume: store.costume, height: 315, scale: 1.14, shiftY: 28),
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
  final options = const <(String, String?, int)>[
    ('기본 법복', null, 0),
    ('보라 리본', 'assets/images/ribbon.png', 60),
    ('판사 모자', 'assets/images/haksamo.png', 120),
    ('왕관', 'assets/images/crown.png', 200),
  ];
  @override
  void initState() {super.initState();selection = widget.store.costume;}

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('판사 꾸미기')),
    body: SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      MiCard(color: MiColors.lavenderPale, child: Column(children: [
        JudgeOutfitPreview(costume: selection, height: 255),
        const SizedBox(height: 9),
        Text(selection, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: MiColors.plum)),
        const Text('착용 미리보기', style: TextStyle(color: MiColors.muted, fontSize: 12)),
      ])),
      const SizedBox(height: 14),
      const Align(alignment: Alignment.centerLeft, child: Text('획득한 아이템', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: MiColors.plum))),
      const SizedBox(height: 10),
      Expanded(child: GridView.builder(
        itemCount: options.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.25),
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
                SizedBox(
                  height: 58,
                  child: Opacity(
                    opacity: locked ? 0.4 : 1.0,
                    child: item.$2 == null
                        ? const Icon(Icons.gavel_rounded, color: MiColors.lavender, size: 35)
                        : Image.asset(item.$2!, width: 72, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 5),
                Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(locked ? '잠금 · ${item.$3} XP 필요' : selected ? '착용 중' : '사용 가능', style: const TextStyle(color: MiColors.muted, fontSize: 11)),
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


/// Character preview for "내 판사" and "판사 꾸미기".
/// The judge base stays still; only the selected transparent accessory is layered above it.
class JudgeOutfitPreview extends StatelessWidget {
  const JudgeOutfitPreview({super.key, required this.costume, this.height = 225, this.scale = 1.0, this.shiftY = 0});

  final String costume;
  final double height;
  /// Only the My Judge tab opts in to this slightly larger preview.
  final double scale;
  /// Move character and accessories down together (logical pixels).
  final double shiftY;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: ColoredBox(
        color: MiColors.lavenderPale,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // cropped judge_base.png has approximately 1316:1033 aspect ratio.
            final width = constraints.maxWidth;
            // Make the cat larger while keeping the whole character inside
            // the preview on both narrow phones and desktop-sized windows.
            final fittedWidth = width * 0.96 < height * 1.20
                ? width * 0.96
                : height * 1.20;
            final baseWidth = fittedWidth * scale;
            final baseHeight = baseWidth * 1033 / 1316;
            final left = (width - baseWidth) / 2;
            // Shift the whole character, including accessories, in one place.
            // Only the My Judge tab sets shiftY; the dressing room is unchanged.
            final top = height - baseHeight - 4 + shiftY;

            String? asset;
            double accessoryWidth = 0;
            double accessoryLeft = 0;
            double accessoryTop = 0;
            switch (costume) {
              case '보라 리본':
                asset = 'assets/images/ribbon.png';
                // Tuck the ribbon onto the upper right ear, not beyond its edge.
                accessoryWidth = baseWidth * 0.26;
                accessoryLeft = left + baseWidth * 0.54;
                accessoryTop = top + baseWidth * 0.015;
                break;
              case '판사 모자':
                asset = 'assets/images/haksamo.png';
                accessoryWidth = baseWidth * 0.32;
                accessoryLeft = left + (baseWidth - accessoryWidth) / 2;
                accessoryTop = top - baseWidth * 0.025;
                break;
              case '왕관':
                asset = 'assets/images/crown.png';
                accessoryWidth = baseWidth * 0.31;
                accessoryLeft = left + (baseWidth - accessoryWidth) / 2;
                accessoryTop = top - baseWidth * 0.025;
                break;
            }

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: left,
                  top: top,
                  width: baseWidth,
                  child: Image.asset('assets/images/judge_base.png', fit: BoxFit.contain),
                ),
                if (asset != null)
                  Positioned(
                    left: accessoryLeft,
                    top: accessoryTop,
                    width: accessoryWidth,
                    child: Image.asset(asset, fit: BoxFit.contain),
                  ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
