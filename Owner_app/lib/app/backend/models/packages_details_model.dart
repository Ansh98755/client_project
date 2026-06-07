import 'package:owner/app/backend/models/specialist_model.dart';
import 'package:owner/app/util/json_parser.dart';

class PackagesDetailsModel {
  int? id;
  int? uid;
  int? packageFrom;
  String? name;
  String? cover;
  String? serviceId;
  String? descriptions;
  String? images;
  double? duration;
  double? price;
  double? off;
  double? discount;
  String? specialistIds;
  String? extraField;
  int? status;
  List<Services>? services;
  List<Specialist>? specialist;
  late bool? isBooked;

  PackagesDetailsModel(
      {this.id,
      this.uid,
      this.packageFrom,
      this.name,
      this.cover,
      this.serviceId,
      this.descriptions,
      this.images,
      this.duration,
      this.price,
      this.off,
      this.discount,
      this.specialistIds,
      this.extraField,
      this.status,
      this.services,
      this.isBooked = false,
      this.specialist});

  PackagesDetailsModel.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    uid = json.parseInt('uid');
    packageFrom = json.parseInt('package_from');
    name = json['name'];
    cover = json['cover'];
    serviceId = json['service_id'];
    descriptions = json['descriptions'];
    images = json['images'];
    duration = json.parseDouble('duration');
    price = json.parseDouble('price');
    off = json.parseDouble('off');
    discount = json.parseDouble('discount');
    specialistIds = json['specialist_ids'];
    extraField = json['extra_field'];
    status = json.parseInt('status');
    isBooked = json['isBooked'];
    if (json['services'] != null) {
      services = <Services>[];
      json['services'].forEach((v) {
        services!.add(Services.fromJson(v));
      });
    }
    if (json['specialist'] != null) {
      specialist = <Specialist>[];
      json['specialist'].forEach((v) {
        specialist!.add(Specialist.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['uid'] = uid;
    data['package_from'] = packageFrom;
    data['name'] = name;
    data['cover'] = cover;
    data['service_id'] = serviceId;
    data['descriptions'] = descriptions;
    data['images'] = images;
    data['duration'] = duration;
    data['price'] = price;
    data['off'] = off;
    data['discount'] = discount;
    data['specialist_ids'] = specialistIds;
    data['extra_field'] = extraField;
    data['status'] = status;
    data['isBooked'] = isBooked;
    if (services != null) {
      data['services'] = services!.map((v) => v.toJson()).toList();
    }
    if (specialist != null) {
      data['specialist'] = specialist!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  void add(SpecialistModel services) {}
}

class Services {
  int? id;
  String? name;
  String? cover;
  double? price;

  Services({this.id, this.name, this.cover, this.price});

  Services.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    name = json['name'];
    cover = json['cover'];
    price = json.parseDouble('price') ?? 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['cover'] = cover;
    return data;
  }
}

class Specialist {
  int? id;
  String? firstName;
  String? lastName;
  String? cover;

  Specialist({this.id, this.firstName, this.lastName, this.cover});

  Specialist.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    firstName = json['first_name'];
    lastName = json['last_name'];
    cover = json['cover'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['cover'] = cover;
    return data;
  }
}
