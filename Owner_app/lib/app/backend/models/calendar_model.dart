import 'package:owner/app/util/json_parser.dart';

class CalendarModel {
  int? count;
  String? dayName;
  String? day;
  double? total;

  CalendarModel({this.count, this.dayName, this.day, this.total});

  CalendarModel.fromJson(Map<String, dynamic> json) {
    count = json.parseInt('count');
    dayName = json['day_name']?.toString();
    day = json['day']?.toString();
    total = json.parseDouble('total');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['count'] = count;
    data['day_name'] = dayName;
    data['day'] = day;
    data['total'] = total;
    return data;
  }
}
