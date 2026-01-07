

import '../constants.dart';

class MessageReplyModel {
  final String message;
  final String senderUID;
  final String senderName;
  final String senderImage;
  final MessageEnum messageType;
  final bool isMe;

  MessageReplyModel({
    required this.message,
    required this.senderUID,
    required this.senderName,
    required this.senderImage,
    required this.messageType,
    required this.isMe,
  });

  // to map
  Map<String, dynamic> toMap() {
    return {
      Constants.message: message,
      Constants.senderUID: senderUID,
      Constants.senderName: senderName,
      Constants.senderImage: senderImage,
      Constants.messageType: messageType.name, // Utilisation du nom de l'énumération
      Constants.isMe: isMe,
    };
  }

  // from map
  factory MessageReplyModel.fromMap(Map<String, dynamic> map) {
    // Gestion de la conversion de messageType
    final messageTypeStr = map[Constants.messageType]?.toString() ?? "";
    final messageType = MessageEnum.values
        .firstWhere((e) => e.name == messageTypeStr, orElse: () => MessageEnum.text);

    return MessageReplyModel(
      message: map[Constants.message] ?? "",
      senderUID: map[Constants.senderUID] ?? "",
      senderName: map[Constants.senderName] ?? "",
      senderImage: map[Constants.senderImage] ?? "",
      messageType: messageType, // Utilisation de la gestion d'erreurs
      isMe: map[Constants.isMe] ?? false,
    );
  }
}
