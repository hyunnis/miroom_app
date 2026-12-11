import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class MiRoomStore extends ChangeNotifier {
  MiRoomStore._(this._prefs);

  final SharedPreferencesAsync _prefs;
  bool onboarded = false;
  bool signedIn = false;
  String email = '';
  String nickname = '아기판사';
  String profileName = '';
  String profilePhotoBase64 = '';
  int dailyGoal = 3;
  bool notifications = true;
  int totalXp = 0;
  String costume = '기본 법복';
  int selectedTab = 0;
  List<StudyTask> tasks = [];
  List<JudgmentRecord> records = [];
  bool _didMigrateLegacySplit = false;

  // 레벨 초기화 이후 지급된 XP만 취소할 수 있도록 관리합니다.
  // 같은 미션을 체크/해제해도 경험치가 중복 지급되지 않습니다.
  final Set<String> _creditedMissionKeys = <String>{};

  String _missionKey(String taskId, String missionId) =>
      '${Uri.encodeComponent(taskId)}::${Uri.encodeComponent(missionId)}';

  static Future<MiRoomStore> load() async {
    final store = MiRoomStore._(SharedPreferencesAsync());
    try {
      final raw = await store._prefs.getString('mi_room_state');
      if (raw != null) {
        store._fromJson(jsonDecode(raw) as Map<String, dynamic>);
        if (store._didMigrateLegacySplit) await store._save();
      }
    } catch (error) {
      debugPrint('MI+ROOM local data could not be read: $error');
    }
    return store;
  }

  void _fromJson(Map<String, dynamic> data) {
    onboarded = data['onboarded'] == true;
    signedIn = data['signedIn'] == true;
    email = data['email'] as String? ?? '';
    nickname = data['nickname'] as String? ?? '아기판사';
    profileName = data['profileName'] as String? ?? '';
    profilePhotoBase64 = data['profilePhotoBase64'] as String? ?? '';
    dailyGoal = (data['dailyGoal'] as num?)?.toInt() ?? 3;
    notifications = data['notifications'] != false;
    totalXp = (data['totalXp'] as num?)?.toInt() ?? 0;
    costume = data['costume'] as String? ?? '기본 법복';
    tasks = ((data['tasks'] as List?) ?? [])
        .whereType<Map>()
        .map((item) => StudyTask.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    // 예전 v11 방식에서 부모 미션 대신 2개로 늘어난 미완료 항목을
    // 안전하게 감지할 수 있을 때만 중첩 단계로 변환합니다.
    _migrateLegacyUnfinishedSplits();
    records = ((data['records'] as List?) ?? [])
        .whereType<Map>()
        .map((item) => JudgmentRecord.fromJson(Map<String, dynamic>.from(item)))
        .toList();

    _creditedMissionKeys.clear();
    final savedCredits = data['creditedMissionKeys'];
    if (savedCredits is List) {
      _creditedMissionKeys.addAll(savedCredits.whereType<String>());
    } else {
      // v7 이전 저장 데이터 호환: 현재 XP에 포함된 최근 완료 미션만 추정합니다.
      // 레벨을 초기화하여 XP가 0인 상태면 이전 완료 미션은 차감하지 않습니다.
      var creditsRemaining = totalXp ~/ 30;
      for (final record in records) {
        if (creditsRemaining <= 0) break;
        bool linked = false;
        for (final task in tasks) {
          if (task.title != record.taskTitle) continue;
          for (final mission in task.missions) {
            if (mission.done && mission.title == record.title &&
                _creditedMissionKeys.add(_missionKey(task.id, mission.id))) {
              creditsRemaining--;
              linked = true;
              break;
            }
          }
          if (linked) break;
        }
      }
    }
  }

  // v11 저장 형식: originalId-split-timestamp-0, ...-1.
  // 두 미션 모두 미완료이고 제목 규칙이 명확할 때만 자동 복구.
  // 완료된 미션은 기존 판결과 XP를 보호하기 위해 그대로 둡니다.
  void _migrateLegacyUnfinishedSplits() {
    final oldId = RegExp(r'^(.*)-split-(\d+)-(\d+)$');
    for (final task in tasks) {
      var i = 0;
      while (i + 1 < task.missions.length) {
        final first = task.missions[i];
        final second = task.missions[i + 1];
        final match1 = oldId.firstMatch(first.id);
        final match2 = oldId.firstMatch(second.id);
        if (match1 == null || match2 == null ||
            match1.group(1) != match2.group(1) ||
            match1.group(2) != match2.group(2) ||
            match1.group(3) != '0' || match2.group(3) != '1' ||
            first.done || second.done ||
            !first.title.endsWith(' 준비하기')) {
          i++;
          continue;
        }
        final parentTitle = first.title.substring(0, first.title.length - ' 준비하기'.length);
        if (parentTitle.isEmpty || !second.title.startsWith('$parentTitle ')) {
          i++;
          continue;
        }
        final originalId = match1.group(1)!;
        task.missions.replaceRange(i, i + 2, [
          SmallMission(
            id: originalId,
            title: parentTitle,
            minutes: first.minutes + second.minutes,
            substeps: [
              MissionSubstep(id: '$originalId-legacy-0', title: first.title),
              MissionSubstep(id: '$originalId-legacy-1', title: second.title),
            ],
          ),
        ]);
        _didMigrateLegacySplit = true;
        i++;
      }
    }
  }

  Future<void> _save() async {
    notifyListeners();
    try {
      await _prefs.setString('mi_room_state', jsonEncode({
        'onboarded': onboarded,
        'signedIn': signedIn,
        'email': email,
        'nickname': nickname,
        'profileName': profileName,
        'profilePhotoBase64': profilePhotoBase64,
        'dailyGoal': dailyGoal,
        'notifications': notifications,
        'totalXp': totalXp,
        'costume': costume,
        'tasks': tasks.map((task) => task.toJson()).toList(),
        'records': records.map((record) => record.toJson()).toList(),
        'creditedMissionKeys': _creditedMissionKeys.toList(),
      }));
    } catch (error) {
      debugPrint('MI+ROOM local data could not be saved: $error');
    }
  }

  Future<void> finishOnboarding() async {
    onboarded = true;
    await _save();
  }

  Future<void> enterDemo({required String enteredEmail, String? name, int? goal}) async {
    signedIn = true;
    email = enteredEmail;
    if (name != null && name.trim().isNotEmpty) nickname = name.trim();
    if (goal != null) dailyGoal = goal;
    if (tasks.isEmpty && records.isEmpty) {
      tasks.add(StudyTask(
        id: 'welcome-task',
        title: '오늘의 작은 시작',
        createdAt: DateTime.now(),
        missions: [
          SmallMission(id: 'welcome-1', title: '강의 자료 열기', minutes: 5),
          SmallMission(id: 'welcome-2', title: '레포트 작성하기', minutes: 20),
          SmallMission(id: 'welcome-3', title: '20분 집중하기', minutes: 20),
        ],
      ));
    }
    await _save();
  }

  Future<void> logout() async {
    signedIn = false;
    selectedTab = 0;
    await _save();
  }

  // 100 XP마다 레벨 상승. 직급은 Lv.1~6에서 차례로 승진합니다.
  // 최고 직급에 도달한 뒤에도 레벨과 경험치는 계속 쌓입니다.
  static const List<String> judgeRanks = <String>[
    '아기판사',
    '판사',
    '부장판사',
    '법원장',
    '대법관',
    '대법원장',
  ];

  int get level => 1 + (totalXp ~/ 100);
  int get levelProgress => totalXp % 100;
  String get judgeTitle => judgeRanks[level >= judgeRanks.length ? judgeRanks.length - 1 : level - 1];
  String? get nextJudgeTitle => level >= judgeRanks.length ? null : judgeRanks[level];
  int get xpUntilNextRank => nextJudgeTitle == null ? 0 : 100 - levelProgress;
  int get completedMissions => records.length;

  MissionSelection? get nextMission {
    for (final task in tasks) {
      for (final mission in task.missions) {
        if (!mission.done) return MissionSelection(task, mission);
      }
    }
    return null;
  }

  int get todayCompleted {
    final now = DateTime.now();
    return records.where((record) {
      final date = record.completedAt;
      return date.year == now.year && date.month == now.month && date.day == now.day;
    }).length;
  }

  void setTab(int index) {
    selectedTab = index;
    notifyListeners();
  }

  /// 전체 미션 진행률은 판결 기록 초기화 여부와 관계없이 체크 상태로 계산합니다.
  int get missionCount => tasks.fold<int>(0, (sum, task) => sum + task.missions.length);
  int get doneMissionCount => tasks.fold<int>(0, (sum, task) => sum + task.completedCount);
  double get overallProgress => missionCount == 0 ? 0 : doneMissionCount / missionCount;

  /// 미완료 과제의 마감일만 변경합니다. 미션, 판결, 경험치는 그대로 둡니다.
  Future<bool> rescheduleTask(String taskId, DateTime date) async {
    final index = tasks.indexWhere((task) => task.id == taskId);
    if (index < 0 || tasks[index].isCompleted) return false;
    tasks[index].dueAt = DateTime(date.year, date.month, date.day);
    await _save();
    return true;
  }

  /// 기존 미션 번호는 그대로 두고, 그 안에 2~5개의 세부 단계를 만듭니다.
  /// 이미 완료된 세부 단계가 있으면 진행 기록 보호를 위해 수정하지 않습니다.
  Future<bool> splitIncompleteMission(
    String taskId,
    String missionId,
    List<String> newTitles,
  ) async {
    final taskIndex = tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex < 0) return false;
    final task = tasks[taskIndex];
    final missionIndex = task.missions.indexWhere((mission) => mission.id == missionId);
    if (missionIndex < 0) return false;
    final mission = task.missions[missionIndex];
    if (mission.done || mission.substeps.any((step) => step.done)) return false;

    final titles = newTitles.map((title) => title.trim())
        .where((title) => title.isNotEmpty).toList();
    if (titles.length < 2 || titles.length > 5) return false;
    final stamp = DateTime.now().microsecondsSinceEpoch;
    mission.substeps
      ..clear()
      ..addAll([
        for (var i = 0; i < titles.length; i++)
          MissionSubstep(
            id: '${mission.id}-step-$stamp-$i',
            title: titles[i],
          ),
      ]);
    await _save();
    return true;
  }

  /// 세부 단계는 각각 체크하되, 모두 완료했을 때 원래 미션에만 +30 XP 지급.
  /// 전부 완료 후 하나를 해제하면 판결과 보상도 다시 되돌립니다.
  Future<bool> toggleMissionSubstep(
    String taskId, String missionId, String substepId,
  ) async {
    final taskIndex = tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex < 0) return false;
    final task = tasks[taskIndex];
    final missionIndex = task.missions.indexWhere((m) => m.id == missionId);
    if (missionIndex < 0) return false;
    final mission = task.missions[missionIndex];
    final stepIndex = mission.substeps.indexWhere((s) => s.id == substepId);
    if (stepIndex < 0) return false;

    final step = mission.substeps[stepIndex];
    step.done = !step.done;
    final allDone = mission.substeps.every((item) => item.done);
    if (allDone && !mission.done) {
      mission.done = true;
      final key = _missionKey(taskId, missionId);
      // MIROOM_VERDICT_V40_STORE: 동일 미션의 XP는 한번만 적립
      final newlyCredited = _creditedMissionKeys.add(key);
      if (newlyCredited) totalXp += 30;
      records.removeWhere((record) => record.id == 'mission:$key');
      records.insert(0, JudgmentRecord(
        id: 'mission:$key',
        title: mission.title,
        taskTitle: task.title,
        completedAt: DateTime.now(),
        xp: 30,
      ));
    } else if (!allDone && mission.done) {
      mission.done = false;
      _reverseMissionCredit(task, mission);
    }
    await _save();
    return true;
  }

  void _reverseMissionCredit(StudyTask task, SmallMission mission) {
    final key = _missionKey(task.id, mission.id);
    if (_creditedMissionKeys.remove(key)) {
      totalXp = totalXp >= 30 ? totalXp - 30 : 0;
    }
    var recordIndex = records.indexWhere((record) => record.id == 'mission:$key');
    if (recordIndex == -1) {
      recordIndex = records.indexWhere((record) =>
          record.taskTitle == task.title && record.title == mission.title);
    }
    if (recordIndex != -1) records.removeAt(recordIndex);
  }

  Future<void> addTask(StudyTask task) async {
    tasks.insert(0, task);
    await _save();
  }

  /// 과제를 취소하면 과제와 미션만 목록에서 제거합니다.
  /// 이미 얻은 XP와 판결 기록은 보존합니다 (달성 이력 보호).
  Future<bool> cancelTask(String taskId) async {
    final index = tasks.indexWhere((task) => task.id == taskId);
    if (index == -1) return false;

    final task = tasks.removeAt(index);
    // 삭제된 미션을 완료 취소할 수 없으므로 XP 크레딧 추적 키만 정리합니다.
    final creditedKeys = task.missions
        .map((mission) => _missionKey(task.id, mission.id))
        .toSet();
    _creditedMissionKeys.removeAll(creditedKeys);
    await _save();
    return true;
  }

  Future<bool> completeMission(String taskId, String missionId) async {
    final taskIndex = tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex == -1) return false;
    final task = tasks[taskIndex];
    final missionIndex = task.missions.indexWhere((mission) => mission.id == missionId);
    if (missionIndex == -1) return false;
    final mission = task.missions[missionIndex];
    if (mission.done) return false;
    // 세부 단계가 있으면 체크를 모두 마쳐야 부모 미션이 완료됩니다.
    if (mission.substeps.isNotEmpty &&
        mission.substeps.any((step) => !step.done)) return false;
    mission.done = true;
    final key = _missionKey(taskId, missionId);
    // MIROOM_VERDICT_V40_STORE: 동일 미션의 XP는 한번만 적립
    final newlyCredited = _creditedMissionKeys.add(key);
    if (newlyCredited) totalXp += 30;
    records.removeWhere((record) => record.id == 'mission:$key');
    records.insert(0, JudgmentRecord(
      // 미션을 명확하게 식별해 체크 해제 시 정확한 판결 기록을 되돌립니다.
      id: 'mission:$key',
      title: mission.title,
      taskTitle: task.title,
      completedAt: DateTime.now(),
      xp: 30,
    ));
    await _save();
    return true;
  }

  /// 완료 체크를 취소합니다. 해당 미션의 판결 기록을 지우고,
  /// 레벨 초기화 이후 받은 XP인 경우에만 +30 XP 보상을 되돌립니다.
  Future<bool> uncompleteMission(String taskId, String missionId) async {
    final taskIndex = tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex == -1) return false;
    final task = tasks[taskIndex];
    final missionIndex = task.missions.indexWhere((mission) => mission.id == missionId);
    if (missionIndex == -1) return false;
    final mission = task.missions[missionIndex];
    if (!mission.done) return false;

    mission.done = false;
    // 부모 완료를 취소하면 세부 단계도 모두 새로 시작할 수 있습니다.
    for (final step in mission.substeps) {
      step.done = false;
    }
    _reverseMissionCredit(task, mission);

    await _save();
    return true;
  }

  /// 개발/시연용: 기존 과제와 판결 기록은 유지하고 경험치만 초기화합니다.
  Future<void> resetJudgeLevel() async {
    totalXp = 0;
    _creditedMissionKeys.clear();
    await _save();
  }

  /// 판결 기록 목록과 최근 성취 통계만 초기화합니다.
  /// 과제/미션 체크 상태, 레벨, 경험치와 계정 설정은 유지합니다.
  Future<void> clearJudgmentHistory() async {
    records.clear();
    await _save();
  }

  Future<void> setCostume(String newCostume) async {
    costume = newCostume;
    await _save();
  }

  /// 이름/닉네임/사진만 수정합니다. 미션, XP, 판결 기록은 유지합니다.
  /// photoBase64가 null이면 기존 사진 유지, ''이면 사진 제거.
  Future<void> updateProfile({
    required String name,
    required String newNickname,
    String? photoBase64,
  }) async {
    final cleanedNickname = newNickname.trim();
    if (cleanedNickname.isEmpty) {
      throw ArgumentError('닉네임을 입력해 주세요.');
    }
    profileName = name.trim();
    nickname = cleanedNickname;
    if (photoBase64 != null) profilePhotoBase64 = photoBase64;
    await _save();
  }

  Future<void> setNotifications(bool enabled) async {
    notifications = enabled;
    await _save();
  }

  Future<void> setDailyGoal(int goal) async {
    dailyGoal = goal;
    await _save();
  }
}
