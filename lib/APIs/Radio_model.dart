// ignore_for_file: file_names

class RadioModel {
  final List<Radio>? radios;

  RadioModel({this.radios});

  factory RadioModel.fromJson(Map<String, dynamic> json) {
    var radiosList = json['radios'] as List;
    List<Radio> radios = radiosList.map((i) => Radio.fromJson(i)).toList();

    return RadioModel(radios: radios);
  }
}

class Radio {
  final int? id;
  final String? name;
  final String? url;
  final String? recentDate;

  Radio({this.id, this.name, this.url, this.recentDate});

  factory Radio.fromJson(Map<String, dynamic> json) {
    return Radio(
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
