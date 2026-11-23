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
  int dailyGoal = 3;
  bool notifications = true;
  int totalXp = 0;
  String costume = '기본 법복';
  int selectedTab = 0;
  List<StudyTask> tasks = [];
  List<JudgmentRecord> records = [];

  static Future<MiRoomStore> load() async {
    final store = MiRoomStore._(SharedPreferencesAsync());
    try {
      final raw = await store._prefs.getString('mi_room_state');
      if (raw != null) store._fromJson(jsonDecode(raw) as Map<String, dynamic>);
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
    dailyGoal = (data['dailyGoal'] as num?)?.toInt() ?? 3;
    notifications = data['notifications'] != false;
    totalXp = (data['totalXp'] as num?)?.toInt() ?? 0;
    costume = data['costume'] as String? ?? '기본 법복';
    tasks = ((data['tasks'] as List?) ?? [])
        .whereType<Map>()
        .map((item) => StudyTask.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    records = ((data['records'] as List?) ?? [])
        .whereType<Map>()
        .map((item) => JudgmentRecord.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> _save() async {
    notifyListeners();
    try {
      await _prefs.setString('mi_room_state', jsonEncode({
        'onboarded': onboarded,
        'signedIn': signedIn,
        'email': email,
        'nickname': nickname,
        'dailyGoal': dailyGoal,
        'notifications': notifications,
        'totalXp': totalXp,
        'costume': costume,
        'tasks': tasks.map((task) => task.toJson()).toList(),
        'records': records.map((record) => record.toJson()).toList(),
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

  Future<void> addTask(StudyTask task) async {
    tasks.insert(0, task);
    await _save();
  }

  Future<bool> completeMission(String taskId, String missionId) async {
    final taskIndex = tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex == -1) return false;
    final task = tasks[taskIndex];
    final missionIndex = task.missions.indexWhere((mission) => mission.id == missionId);
    if (missionIndex == -1) return false;
    final mission = task.missions[missionIndex];
    if (mission.done) return false;
    mission.done = true;
    totalXp += 30;
    records.insert(0, JudgmentRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: mission.title,
      taskTitle: task.title,
      completedAt: DateTime.now(),
      xp: 30,
    ));
    await _save();
    return true;
  }

  /// 개발/시연용: 기존 과제와 판결 기록은 유지하고 경험치만 초기화합니다.
  Future<void> resetJudgeLevel() async {
    totalXp = 0;
    await _save();
  }

  Future<void> setCostume(String newCostume) async {
    costume = newCostume;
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
