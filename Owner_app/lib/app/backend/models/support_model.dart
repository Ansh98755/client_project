import 'package:owner/app/util/json_parser.dart';

class SupportModel {
  int? id;
  String? firstName;
  String? lastName;

  SupportModel({this.id, this.firstName, this.lastName});

  SupportModel.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    firstName = json['first_name'];
    lastName = json['last_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    return data;
  }
}
