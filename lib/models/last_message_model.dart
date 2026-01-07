

import '../constants.dart';

class LastMessageModel {
  final String senderUID;
  final String contactUID;
  final String contactName;
  final String contactImage;
  final String message;
  final MessageEnum messageType;
  final DateTime timeSent;
  final bool isSeen;

  LastMessageModel({
    required this.senderUID,
    required this.contactUID,
    required this.contactName,
    required this.contactImage,
    required this.message,
    required this.messageType,
    required this.timeSent,
    required this.isSeen,
  });

  // to map
  Map<String, dynamic> toMap() {
    return {
      Constants.senderUID: senderUID,
      Constants.contactUID: contactUID,
      Constants.contactName: contactName,
      Constants.contactImage: contactImage,
      Constants.message: message,
      Constants.messageType: messageType.name,
      Constants.timeSent: timeSent.microsecondsSinceEpoch, // Correction ici
      Constants.isSeen: isSeen,
    };
  }

  // from map
  factory LastMessageModel.fromMap(Map<String, dynamic> map) {
    return LastMessageModel(
      senderUID: map[Constants.senderUID] ?? "",
      contactUID: map[Constants.contactUID] ?? "",
      contactName: map[Constants.contactName] ?? "",
      contactImage: map[Constants.contactImage] ?? "",
      message: map[Constants.message] ?? "",
      messageType: MessageEnum.values.byName(map[Constants.messageType].toString()),
      timeSent: DateTime.fromMicrosecondsSinceEpoch(map[Constants.timeSent] ?? 0), // Correction ici
      isSeen: map[Constants.isSeen] ?? false,
    );
  }

  LastMessageModel copyWith({
    String? contactUID,
    String? contactName,
    String? contactImage,
  }) {
    return LastMessageModel(
      senderUID: senderUID,
      contactUID: contactUID ?? this.contactUID,
      contactName: contactName ?? this.contactName,
      contactImage: contactImage ?? this.contactImage,
      message: message,
      messageType: messageType,
      timeSent: timeSent,
      isSeen: isSeen,
    );
  }
}
