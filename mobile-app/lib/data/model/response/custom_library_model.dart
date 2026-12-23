class customlibrary {
  bool? status;
  String? message;
  List<Data>? data;

  customlibrary({this.status, this.message, this.data});

  customlibrary.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  dynamic? id;
  int? position;
  String? enShortName;
  String? arShortName;
  String? thumbnailImage;
  dynamic? pdf;
  dynamic? audio;

  Data(
      {this.id,
        this.position,
        this.enShortName,
        this.arShortName,
        this.thumbnailImage,
        this.pdf, this.audio});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    position = json['position'];
    enShortName = json['en_short_name'];
    arShortName = json['ar_short_name'];
    thumbnailImage = json['thumbnail_image'];
    pdf = json['pdf'];
    audio = json['audio'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['position'] = this.position;
    data['en_short_name'] = this.enShortName;
    data['ar_short_name'] = this.arShortName;
    data['thumbnail_image'] = this.thumbnailImage;
    data['pdf'] = this.pdf;
    data['audio'] = this.audio;
    return data;
  }
}
