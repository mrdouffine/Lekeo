import 'package:date_format/date_format.dart';
import 'package:flutter/material.dart';

import 'package:swipe_to/swipe_to.dart';

import '../models/message_model.dart';

class ContactMessageWidget extends StatelessWidget {
  const ContactMessageWidget({super.key, required this.message, required this.onRightSwape});


  final MessageModel message;
  final Function() onRightSwape;

  @override
  Widget build(BuildContext context) {
    final time = formatDate(message.timeSent, [hh, ':', nn, ' ']);
    return SwipeTo(
      onRightSwipe: (details) {
        onRightSwape();
      },
      child: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.7,
            minWidth: MediaQuery.of(context).size.width * 0.3,
          ), // BoxConstraints
          child: Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8.0),
            ), // BoxDecoration
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                      left: 10.0, right: 30.0, top: 5, bottom: 20.0),
                  child: Text(
                    message.message,
                    style: const TextStyle(color: Colors.black),
                  ),
                ), // Text
                Positioned(
                  bottom: 4,
                  right: 10,
                  child: Text(
                    time,
                    style: const TextStyle(color: Colors.black, fontSize: 10),
                  ), // Text
                ), // Positioned
              ],
            ), // Stack
          ), // Container
        ),
      ),
    ); // ConstrainedBox // Align
  }
}
