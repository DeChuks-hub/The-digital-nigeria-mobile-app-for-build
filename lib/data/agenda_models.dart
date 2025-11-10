class Agenda {
  final int id;
  final String title;
  final String? description;
  final String? date;       // 'YYYY-MM-DD'
  final String? startTime;  // 'HH:mm' or null
  final String? endTime;    // 'HH:mm' or null
  final String? room;

  final SpeakerMini? speaker;

  Agenda({
    required this.id,
    required this.title,
    this.description,
    this.date,
    this.startTime,
    this.endTime,
    this.room,
    this.speaker,
  });

  factory Agenda.fromJson(Map<String, dynamic> json) => Agenda(
    id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
    title: json['title'] ?? '',
    description: json['description'],
    date: json['date'],
    startTime: json['start_time'] ?? json['startTime'],
    endTime: json['end_time'] ?? json['endTime'],
    room: json['room'],
    speaker: json['speaker'] != null
        ? SpeakerMini.fromJson(json['speaker'] as Map<String, dynamic>)
        : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'date': date,
    'start_time': startTime,
    'end_time': endTime,
    'room': room,
    'speaker': speaker?.toJson(),
  };
}

class SpeakerMini {
  final String? name;
  final String? org;

  SpeakerMini({this.name, this.org});

  factory SpeakerMini.fromJson(Map<String, dynamic> json) => SpeakerMini(
    name: json['name'],
    org: json['org'] ?? json['company'],
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'org': org,
  };
}
