import 'dart:convert';

import 'package:jiffy/jiffy.dart';
import 'package:owner/app/backend/models/address_model.dart';
import 'package:owner/app/backend/models/service_cart_model.dart';
import 'package:owner/app/util/json_parser.dart';

class AppointmentDetailsModel {
  int? id;
  int? uid;
  int? freelancerId;
  int? salonId;
  int? specialistId;
  int? appointmentsTo;
  AddressModel? address;
  ServiceCartModel? items;
  int? couponId;
  String? coupon;
  double? discount;
  double? distanceCost;
  double? total;
  double? serviceTax;
  double? grandTotal;
  int? payMethod;
  String? paid;
  String? saveDate;
  String? slot;
  int? walletUsed;
  double? walletPrice;
  String? notes;
  String? createdAt;
  String? extraField;
  int? status;
  SalonInfo? salonInfo;
  IndividualInfo? individualInfo;
  UserModel? userInfo;
  SpecialistInfo? specialistInfo;

  AppointmentDetailsModel({
    this.id,
    this.uid,
    this.freelancerId,
    this.salonId,
    this.specialistId,
    this.appointmentsTo,
    this.address,
    this.items,
    this.couponId,
    this.coupon,
    this.discount,
    this.distanceCost,
    this.total,
    this.serviceTax,
    this.grandTotal,
    this.payMethod,
    this.paid,
    this.saveDate,
    this.slot,
    this.walletUsed,
    this.walletPrice,
    this.notes,
    this.extraField,
    this.status,
    this.createdAt,
    this.salonInfo,
    this.individualInfo,
    this.userInfo,
    this.specialistInfo,
  });

  AppointmentDetailsModel.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    uid = json.parseInt('uid');
    freelancerId = json.parseInt('freelancer_id');
    salonId = json.parseInt('salon_id');
    specialistId = json.parseInt('specialist_id');
    appointmentsTo = json.parseInt('appointments_to');
    if ((json.parseInt('appointments_to') ?? 0) == 1) {
      address = AddressModel.fromJson(jsonDecode(json['address']));
    } else {
      address = AddressModel();
    }
    if (json.containsKey('items') && json['items'] != null && json['items'] != '') {
      items = ServiceCartModel.fromJson(jsonDecode(json['items']));
    } else {
      items = ServiceCartModel();
    }
    couponId = json.parseInt('coupon_id');
    coupon = json['coupon'];
    discount = json.parseDouble('discount');
    distanceCost = json.parseDouble('distance_cost');
    total = json.parseDouble('total');
    serviceTax = json.parseDouble('serviceTax');
    grandTotal = json.parseDouble('grand_total');
    payMethod = json.parseInt('pay_method');
    paid = json['paid'];
    saveDate = Jiffy.parse(json['save_date']).yMMMMd;
    slot = json['slot'];
    walletUsed = json.parseInt('wallet_used');
    walletPrice = json.parseDouble('wallet_price');
    notes = json['notes'];
    extraField = json['extra_field'];
    status = json['status'];
    createdAt = json['created_at'];
    if (json.containsKey('salonInfo')) {
      salonInfo = json['salonInfo'] != null ? SalonInfo.fromJson(json['salonInfo']) : null;
    }
    if (json.containsKey('individualInfo')) {
      individualInfo = json['individualInfo'] != null ? IndividualInfo.fromJson(json['individualInfo']) : null;
    }
    if (json.containsKey('userInfo')) {
      userInfo = json['userInfo'] != null ? UserModel.fromJson(json['userInfo']) : null;
    }
    if (json.containsKey('specialistInfo')) {
      specialistInfo = json['specialistInfo'] != null ? SpecialistInfo.fromJson(json['specialistInfo']) : null;
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['uid'] = uid;
    data['freelancer_id'] = freelancerId;
    data['salon_id'] = salonId;
    data['specialist_id'] = specialistId;
    data['appointments_to'] = appointmentsTo;
    data['address'] = address;
    data['items'] = items;
    data['coupon_id'] = couponId;
    data['coupon'] = coupon;
    data['discount'] = discount;
    data['distance_cost'] = distanceCost;
    data['total'] = total;
    data['serviceTax'] = serviceTax;
    data['grand_total'] = grandTotal;
    data['pay_method'] = payMethod;
    data['paid'] = paid;
    data['save_date'] = saveDate;
    data['slot'] = slot;
    data['wallet_used'] = walletUsed;
    data['wallet_price'] = walletPrice;
    data['notes'] = notes;
    data['extra_field'] = extraField;
    data['status'] = status;
    data['created_at'] = createdAt;
    if (salonInfo != null) {
      data['salonInfo'] = salonInfo!.toJson();
    }
    if (specialistInfo != null) {
      data['specialistInfo'] = specialistInfo!.toJson();
    }
    return data;
  }
}

class SalonInfo {
  int? id;
  int? uid;
  String? name;
  String? cover;
  String? categories;
  String? address;
  String? lat;
  String? lng;
  int? cid;
  String? about;
  double? rating;
  int? totalRating;
  String? website;
  String? timing;
  String? images;
  String? zipcode;
  int? serviceAtHome;
  int? verified;
  int? inHome;
  int? popular;
  int? haveShop;
  int? haveStylist;
  String? extraField;
  int? status;

  SalonInfo(
      {this.id,
      this.uid,
      this.name,
      this.cover,
      this.categories,
      this.address,
      this.lat,
      this.lng,
      this.cid,
      this.about,
      this.rating,
      this.totalRating,
      this.website,
      this.timing,
      this.images,
      this.zipcode,
      this.serviceAtHome,
      this.verified,
      this.inHome,
      this.popular,
      this.haveShop,
      this.haveStylist,
      this.extraField,
      this.status});

  SalonInfo.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    uid = json.parseInt('uid');
    name = json['name'];
    cover = json['cover'];
    categories = json['categories'];
    address = json['address'];
    lat = json['lat'];
    lng = json['lng'];
    cid = json.parseInt('cid');
    about = json['about'];
    rating = json.parseDouble('rating');
    totalRating = json.parseInt('total_rating');
    website = json['website'];
    timing = json['timing'];
    images = json['images'];
    zipcode = json['zipcode'];
    serviceAtHome = json.parseInt('service_at_home');
    verified = json.parseInt('verified');
    inHome = json.parseInt('in_home');
    popular = json.parseInt('popular');
    haveShop = json.parseInt('have_shop');
    haveStylist = json.parseInt('have_stylist');
    extraField = json['extra_field'];
    status = json.parseInt('status');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['uid'] = uid;
    data['name'] = name;
    data['cover'] = cover;
    data['categories'] = categories;
    data['address'] = address;
    data['lat'] = lat;
    data['lng'] = lng;
    data['cid'] = cid;
    data['about'] = about;
    data['rating'] = rating;
    data['total_rating'] = totalRating;
    data['website'] = website;
    data['timing'] = timing;
    data['images'] = images;
    data['zipcode'] = zipcode;
    data['service_at_home'] = serviceAtHome;
    data['verified'] = verified;
    data['in_home'] = inHome;
    data['popular'] = popular;
    data['have_shop'] = haveShop;
    data['have_stylist'] = haveStylist;
    data['extra_field'] = extraField;
    data['status'] = status;
    return data;
  }
}

class IndividualInfo {
  int? id;
  int? uid;
  String? background;
  String? categories;
  String? address;
  String? lat;
  String? lng;
  String? cid;
  String? about;
  double? rating;
  double? feeStart;
  int? totalRating;
  String? website;
  String? timing;
  String? images;
  String? zipcode;
  int? verified;
  int? inHome;
  int? popular;
  int? haveShop;
  String? extraField;
  int? status;
  String? createdAt;
  String? updatedAt;
  String? firstName;
  String? lastName;

  IndividualInfo(
      {this.id,
      this.uid,
      this.background,
      this.categories,
      this.address,
      this.lat,
      this.lng,
      this.cid,
      this.about,
      this.rating,
      this.feeStart,
      this.totalRating,
      this.website,
      this.timing,
      this.images,
      this.zipcode,
      this.verified,
      this.inHome,
      this.popular,
      this.haveShop,
      this.extraField,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.firstName,
      this.lastName});

  IndividualInfo.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    uid = json.parseInt('uid');
    background = json['background'];
    categories = json['categories'];
    address = json['address'];
    lat = json['lat'];
    lng = json['lng'];
    cid = json['cid'];
    about = json['about'];
    rating = json.parseDouble('rating');
    feeStart = json.parseDouble('fee_start');
    totalRating = json.parseInt('total_rating');
    website = json['website'];
    timing = json['timing'];
    images = json['images'];
    zipcode = json['zipcode'];
    verified = json.parseInt('verified');
    inHome = json.parseInt('in_home');
    popular = json.parseInt('popular');
    haveShop = json.parseInt('have_shop');
    extraField = json['extra_field'];
    status = json.parseInt('status');
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    firstName = json['first_name'];
    lastName = json['last_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['uid'] = uid;
    data['background'] = background;
    data['categories'] = categories;
    data['address'] = address;
    data['lat'] = lat;
    data['lng'] = lng;
    data['cid'] = cid;
    data['about'] = about;
    data['rating'] = rating;
    data['fee_start'] = feeStart;
    data['total_rating'] = totalRating;
    data['website'] = website;
    data['timing'] = timing;
    data['images'] = images;
    data['zipcode'] = zipcode;
    data['verified'] = verified;
    data['in_home'] = inHome;
    data['popular'] = popular;
    data['have_shop'] = haveShop;
    data['extra_field'] = extraField;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    return data;
  }
}

class UserModel {
  int? id;
  String? firstName;
  String? lastName;
  String? email;
  String? countryCode;
  String? mobile;
  String? cover;
  int? gender;
  String? type;
  String? fcmToken;
  String? stripeKey;
  String? extraField;
  int? status;
  String? createdAt;
  String? updatedAt;

  UserModel({this.id, this.firstName, this.lastName, this.email, this.countryCode, this.mobile, this.cover, this.gender, this.type, this.fcmToken, this.stripeKey, this.extraField, this.status, this.createdAt, this.updatedAt});

  UserModel.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    firstName = json['first_name'];
    lastName = json['last_name'];
    email = json['email'];
    countryCode = json['country_code'];
    mobile = json['mobile'];
    cover = json['cover'];
    gender = json.parseInt('gender');
    type = json['type'];
    fcmToken = json['fcm_token'];
    stripeKey = json['stripe_key'];
    extraField = json['extra_field'];
    status = json.parseInt('status');
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['email'] = email;
    data['country_code'] = countryCode;
    data['mobile'] = mobile;
    data['cover'] = cover;
    data['gender'] = gender;
    data['type'] = type;
    data['fcm_token'] = fcmToken;
    data['stripe_key'] = stripeKey;
    data['extra_field'] = extraField;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class SpecialistInfo {
  int? id;
  String? firstName;
  String? lastName;
  String? cover;

  SpecialistInfo({this.id, this.firstName, this.lastName, this.cover});

  SpecialistInfo.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id') ?? 0;
    firstName = json['first_name'];
    lastName = json['last_name'];
    cover = json['cover'] ?? '';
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
