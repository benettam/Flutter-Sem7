class TimerModel {
  final int? id;
  final String name;
  final int duration; // seconds

  TimerModel({this.id, required this.name, required this.duration});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'duration': duration,
    };
  }

  factory TimerModel.fromMap(Map<String, dynamic> map) {
    return TimerModel(
      id: map['id'],
      name: map['name'],
      duration: map['duration'],
    );
  }
}
