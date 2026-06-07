import 'package:owner/app/util/json_parser.dart';

class ServicesModel {
  int? id;
  int? uid;
  int? cateId;
  String? name;
  String? cover;
  double? duration;
  double? price;
  double? off;
  double? discount;
  String? descriptions;
  String? images;
  String? extraField;
  int? status;
  late bool? isChecked;
  WebCatesData? webCatesData;

  ServicesModel({
    this.id,
    this.uid,
    this.cateId,
    this.name,
    this.cover,
    this.duration,
    this.price,
    this.off,
    this.discount,
    this.descriptions,
    this.images,
    this.extraField,
    this.status,
    this.isChecked = false,
    this.webCatesData,
  });

  ServicesModel.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    uid = json.parseInt('uid');
    cateId = json.parseInt('cate_id');
    name = json['name'];
    cover = json['cover'];
    duration = json.parseDouble('duration');
    price = json.parseDouble('price');
    off = json.parseDouble('off');
    discount = json.parseDouble('discount');
    descriptions = json['descriptions'];
    images = json['images'];
    extraField = json['extra_field'];
    status = json.parseInt('status');
    webCatesData = json['web_cates_data'] != null ? WebCatesData.fromJson(json['web_cates_data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['uid'] = uid;
    data['cate_id'] = cateId;
    data['name'] = name;
    data['cover'] = cover;
    data['duration'] = duration;
    data['price'] = price;
    data['off'] = off;
    data['discount'] = discount;
    data['descriptions'] = descriptions;
    data['images'] = images;
    data['extra_field'] = extraField;
    data['isChecked'] = isChecked;
    data['status'] = status;
    if (webCatesData != null) {
      data['web_cates_data'] = webCatesData!.toJson();
    }
    return data;
  }
}

class WebCatesData {
  int? id;
  String? name;
  String? cover;
  String? extraField;
  int? status;

  WebCatesData({this.id, this.name, this.cover, this.extraField, this.status});

  WebCatesData.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    name = json['name'];
    cover = json['cover'];
    extraField = json['extra_field'];
    status = json.parseInt('status');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['cover'] = cover;
    data['extra_field'] = extraField;
    data['status'] = status;
    return data;
  }
}
