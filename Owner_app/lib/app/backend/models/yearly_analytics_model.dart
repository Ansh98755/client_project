import 'package:owner/app/util/json_parser.dart';

class YearlyAnalyticsModel {
  int? count;
  int? dayName;
  int? day;
  double? total;

  YearlyAnalyticsModel({this.count, this.dayName, this.day, this.total});

  YearlyAnalyticsModel.fromJson(Map<String, dynamic> json) {
    count = json.parseInt('count');
    dayName = json.parseInt('day_name');
    day = json.parseInt('day');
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
