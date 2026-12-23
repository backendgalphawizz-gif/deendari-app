class CourseResponse {
  bool? status;
  String? message;
  List<CourseModel>? data;

  CourseResponse({this.status, this.message, this.data});

  CourseResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <CourseModel>[];
      json['data'].forEach((v) {
        data!.add(new CourseModel.fromJson(v));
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

class CourseModel {
  int? id;
  int? position;
  String? enShortName;
  int? courseCategoryId;
  String? arShortName;
  String? thumbnailImage;
  String? video;

  CourseModel(
      {this.id,
        this.position,
        this.enShortName,
        this.courseCategoryId,
        this.arShortName,
        this.thumbnailImage,
        this.video});

  CourseModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    position = json['position'];
    enShortName = json['en_short_name'];
    courseCategoryId = json['course_category_id'];
    arShortName = json['ar_short_name'];
    thumbnailImage = json['thumbnail_image'];
    video = json['video'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['position'] = this.position;
    data['en_short_name'] = this.enShortName;
    data['course_category_id'] = this.courseCategoryId;
    data['ar_short_name'] = this.arShortName;
    data['thumbnail_image'] = this.thumbnailImage;
    data['video'] = this.video;
    return data;
  }
}
