class SmallMission {
  SmallMission({
    required this.id,
    required this.title,
    this.minutes = 20,
    this.done = false,
  });

  final String id;
  String title;
  int minutes;
  bool done;

  factory SmallMission.fromJson(Map<String, dynamic> json) => SmallMission(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        minutes: (json['minutes'] as num?)?.toInt() ?? 20,
        done: json['done'] == true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'minutes': minutes,
        'done': done,
      };
}

class StudyTask {
  StudyTask({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.missions,
    this.dueAt,
    this.note = '',
  });

  final String id;
  String title;
  final DateTime createdAt;
  DateTime? dueAt;
  String note;
  List<SmallMission> missions;

  int get completedCount => missions.where((mission) => mission.done).length;
  bool get isCompleted => missions.isNotEmpty && completedCount == missions.length;

  factory StudyTask.fromJson(Map<String, dynamic> json) => StudyTask(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        dueAt: DateTime.tryParse(json['dueAt'] as String? ?? ''),
        note: json['note'] as String? ?? '',
        missions: ((json['missions'] as List?) ?? [])
            .whereType<Map>()
            .map((item) => SmallMission.fromJson(Map<String, dynamic>.from(item)))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'dueAt': dueAt?.toIso8601String(),
        'note': note,
        'missions': missions.map((mission) => mission.toJson()).toList(),
      };
}

class JudgmentRecord {
  JudgmentRecord({
    required this.id,
    required this.title,
    required this.taskTitle,
    required this.completedAt,
    required this.xp,
  });

  final String id;
  final String title;
  final String taskTitle;
  final DateTime completedAt;
  final int xp;

  factory JudgmentRecord.fromJson(Map<String, dynamic> json) => JudgmentRecord(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        taskTitle: json['taskTitle'] as String? ?? '',
        completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ?? DateTime.now(),
        xp: (json['xp'] as num?)?.toInt() ?? 30,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'taskTitle': taskTitle,
        'completedAt': completedAt.toIso8601String(),
        'xp': xp,
      };
}

class MissionSelection {
  const MissionSelection(this.task, this.mission);
  final StudyTask task;
  final SmallMission mission;
}
