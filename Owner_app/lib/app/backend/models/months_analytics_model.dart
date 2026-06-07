import 'package:owner/app/util/json_parser.dart';

class MonthAnalyticsModel {
  int? count;
  int? dayName;
  int? day;
  double? total;

  MonthAnalyticsModel({this.count, this.dayName, this.day, this.total});

  MonthAnalyticsModel.fromJson(Map<String, dynamic> json) {
    count = json.parseInt('count');
    // Subtract 1 to convert from 1-based day index to 0-based; default to 1 when absent.
    dayName = (json.parseInt('day_name') ?? 1) - 1;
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
