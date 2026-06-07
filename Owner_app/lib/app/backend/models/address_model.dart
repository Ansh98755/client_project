import 'package:owner/app/util/json_parser.dart';

class AddressModel {
  int? id;
  int? uid;
  int? title;
  String? address;
  String? house;
  String? landmark;
  String? pincode;
  String? lat;
  String? lng;
  String? extraField;
  int? status;

  AddressModel({this.id, this.uid, this.title, this.address, this.house, this.landmark, this.pincode, this.lat, this.lng, this.extraField, this.status});

  AddressModel.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    uid = json.parseInt('uid');
    title = json.parseInt('title');
    address = json['address'];
    house = json['house'];
    landmark = json['landmark'];
    pincode = json['pincode'];
    lat = json['lat'];
    lng = json['lng'];
    extraField = json['extra_field'];
    status = json.parseInt('status');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['uid'] = uid;
    data['title'] = title;
    data['address'] = address;
    data['house'] = house;
    data['landmark'] = landmark;
    data['pincode'] = pincode;
    data['lat'] = lat;
    data['lng'] = lng;
    data['extra_field'] = extraField;
    data['status'] = status;
    return data;
  }
}
