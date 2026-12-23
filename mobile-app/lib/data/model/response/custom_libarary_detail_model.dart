class customlibraryDetail {
  bool? status;
  String? message;
  Datas? datas;

  customlibraryDetail({this.status, this.message, this.datas});

  customlibraryDetail.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    datas = json['data'] != null ? new Datas.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.datas != null) {
      data['data'] = this.datas!.toJson();
    }
    return data;
  }
}

class Datas {
  int? id;
  String? arShortName;
  String? enShortName;
  String? thumbnailImage;
  String? pdf;
  dynamic? audio;

  Datas(
      {this.id,
        this.arShortName,
        this.enShortName,
        this.thumbnailImage,
        this.pdf,  this.audio});

  Datas.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    arShortName = json['ar_short_name'];
    enShortName = json['en_short_name'];
    thumbnailImage = json['thumbnail_image'];
    pdf = json['pdf'];
    print('PrintData:_______${json['audio']}______');
    audio = json['audio'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['ar_short_name'] = this.arShortName;
    data['en_short_name'] = this.enShortName;
    data['thumbnail_image'] = this.thumbnailImage;
    data['pdf'] = this.pdf;
    data['audio'] = this.audio;
    return data;
  }
}
