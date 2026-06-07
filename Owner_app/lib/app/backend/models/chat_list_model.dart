import 'package:owner/app/util/json_parser.dart';

class ChatListModel {
  int? id;
  int? senderId;
  int? roomId;
  String? message;
  int? messageType;
  int? reported;
  String? extraFields;
  int? status;
  String? updatedAt;

  ChatListModel({this.id, this.senderId, this.roomId, this.message, this.messageType, this.reported, this.extraFields, this.status, this.updatedAt});

  ChatListModel.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    senderId = json.parseInt('sender_id');
    roomId = json.parseInt('room_id');
    message = json['message'];
    messageType = json.parseInt('message_type');
    reported = json.parseInt('reported');
    extraFields = json['extra_fields'];
    status = json.parseInt('status');
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['sender_id'] = senderId;
    data['room_id'] = roomId;
    data['message'] = message;
    data['message_type'] = messageType;
    data['reported'] = reported;
    data['extra_fields'] = extraFields;
    data['status'] = status;
    data['updated_at'] = updatedAt;
    return data;
  }
}
