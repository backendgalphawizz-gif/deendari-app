class CourseCategoryResponse {
  bool? status;
  String? message;
  List<Data>? data;

  CourseCategoryResponse({this.status, this.message, this.data});

  CourseCategoryResponse.fromJson(Map<String, dynamic> json) {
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
  int? id;
  int? isKid;
  String? createdAt;
  String? updatedAt;
  String? enShortName;
  String? arShortName;
  String? description;
  int? status;
  String? thumbnailImage;

  Data(
      {this.id,
        this.isKid,
        this.createdAt,
        this.updatedAt,
        this.enShortName,
        this.arShortName,
        this.description,
        this.status,
        this.thumbnailImage});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    isKid = json['is_kid'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    enShortName = json['en_short_name'];
    arShortName = json['ar_short_name'];
    description = json['description'];
    status = json['status'];
    thumbnailImage = json['thumbnail_image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['is_kid'] = this.isKid;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['en_short_name'] = this.enShortName;
    data['ar_short_name'] = this.arShortName;
    data['description'] = this.description;
    data['status'] = this.status;
    data['thumbnail_image'] = this.thumbnailImage;
    return data;
  }
}
