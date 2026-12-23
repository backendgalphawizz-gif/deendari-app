class PlanModel {
  dynamic? id;
  String? name;
  dynamic ? price;
  dynamic ? discount;
  int? durationInDays;
  String? description;

  PlanModel({
    this.id,
    this.name,
    this.price,
    this.durationInDays,
    this.description,this.discount
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    return PlanModel(
      id: json['id'],
      name: json['name'],
      price: json['price'],
      discount: json['discount'],
      durationInDays: json['duration_in_days'],
      description: json['description'],
    );
  }
}
class SubPlanModel {
  final int id;
  final int planId;
  final String name;
  final String type;
  final String price;
  final String discount;

  SubPlanModel({
    required this.id,
    required this.planId,
    required this.name,
    required this.type,
    required this.price,
    required this.discount,
  });

  factory SubPlanModel.fromJson(Map<String, dynamic> json) {
    return SubPlanModel(
      id: json['id'],
      planId: json['plan_id'],
      name: json['name'],
      type: json['type'],
      price: json['price'],
      discount: json['discount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plan_id': planId,
      'name': name,
      'type': type,
      'price': price,
      'discount': discount,
    };
  }
}
