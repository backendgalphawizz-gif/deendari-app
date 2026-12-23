class DuaCategory {
  bool? status;
  String? message;
  List<Data>? data;

  DuaCategory({this.status, this.message, this.data});

  DuaCategory.fromJson(Map<String, dynamic> json) {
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
  String? duaCategory;
  String? enShortName;
  String? arShortName;

  Data({this.id, this.duaCategory, this.enShortName, this.arShortName});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    duaCategory = json['dua_category'];
    enShortName = json['en_short_name'];
    arShortName = json['ar_short_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['dua_category'] = this.duaCategory;
    data['en_short_name'] = this.enShortName;
    data['ar_short_name'] = this.arShortName;
    return data;
  }
}
