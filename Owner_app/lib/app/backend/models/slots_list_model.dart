import 'dart:convert';

import 'package:owner/app/backend/models/slots_model.dart';
import 'package:owner/app/util/json_parser.dart';

class SlotListModel {
  int? id;
  int? uid;
  int? weekId;
  List<SlotsModel>? slots;
  String? extraField;
  int? status;

  SlotListModel({this.id, this.uid, this.weekId, this.slots, this.extraField, this.status});

  SlotListModel.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    uid = json.parseInt('uid');
    weekId = json.parseInt('week_id');
    if (json['slots'] != null && json['slots'] != 'NA' && json['slots'] != '') {
      slots = <SlotsModel>[];
      var items = jsonDecode(json['slots']);
      items.forEach((element) {
        slots!.add(SlotsModel.fromJson(element));
      });
    }
    extraField = json['extra_field'];
    status = json.parseInt('status');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['uid'] = uid;
    data['week_id'] = weekId;
    data['slots'] = slots;
    data['extra_field'] = extraField;
    data['status'] = status;
    return data;
  }
}
