import 'package:jiffy/jiffy.dart';
import 'package:owner/app/util/json_parser.dart';

class AnalyticsModel {
  int? count;
  String? dayName;
  String? day;
  double? total;

  AnalyticsModel({this.count, this.dayName, this.day, this.total});

  AnalyticsModel.fromJson(Map<String, dynamic> json) {
    count = json.parseInt('count');
    dayName = Jiffy.parse(json['day_name'].toString()).format(pattern: 'EEEE, dd');
    day = Jiffy.parse(json['day'].toString()).yMMMMd;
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
