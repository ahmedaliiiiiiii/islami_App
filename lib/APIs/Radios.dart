// في ملف Radios.dart - استبدلي الكود بالكامل بهذا:
// ignore_for_file: file_names

class Radios {
  final int? id;
  final String? name;
  final String? url;
  final String? recentDate;

  Radios({this.id, this.name, this.url, this.recentDate});

  factory Radios.fromJson(Map<String, dynamic> json) {
    return Radios(
      id: json['id'],
      name: json['name'],
      url: json['url'],
      recentDate: json['recent_date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'url': url, 'recent_date': recentDate};
  }
}
