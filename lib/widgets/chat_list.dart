import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grouped_list/grouped_list.dart';

import 'package:provider/provider.dart';

import '../models/message_model.dart';
import '../providers/authentication_provider.dart';
import '../providers/chat_provider.dart';
import '../utilities/global_methods.dart';
import 'contact_message_widget.dart';
import 'my_message_widget.dart';

class ChatList extends StatefulWidget {
  const ChatList({super.key, required this.contactUID, required this.groupId});

  final String contactUID;
  final String groupId;

  @override
  State<ChatList> createState() => _ChatListState();
}

class _ChatListState extends State<ChatList> {
  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthenticationProvider>().userModel!.uid;

    return StreamBuilder<List<MessageModel>>(
      stream: context.read<ChatProvider>().getMessagesStream(
        userId: uid,
        contactUID: widget.contactUID,
        isGroup: widget.groupId,
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Something went wrong'),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasData) {
          final messagesList = snapshot.data!;

          if (messagesList.isEmpty) {
            return Center(
              child: Text(
                'Start a conversation',
                textAlign: TextAlign.center,
                style: GoogleFonts.openSans(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            );
          }

          return GroupedListView<dynamic, DateTime>(
            reverse: true,
            elements: messagesList,
            groupBy: (element) {
              return DateTime(
                element.timeSent!.year,
                element.timeSent!.month,
                element.timeSent!.day,
              );
            },
            groupHeaderBuilder: (dynamic groupByValue) =>
                buildDateTime(groupByValue),
            itemBuilder: (context, dynamic element) {
              final isMe = element.senderUID == uid;
              return isMe
                  ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: MyMessageWidget(
                  message: element,
                  onRightSwipe: () {
                    showSnackBar(context, 'Swiped');
                  },
                ),
              )
                  : Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                child: ContactMessageWidget(
                  message: element,
                  // Provide the correct way to handle right swipe
                  // for ContactMessageWidget
                  onRightSwape: () {
                    showSnackBar(context, 'Swiped');
                  },
                ),
              );
            },
            groupComparator: (value1, value2) => value2.compareTo(value1),
            itemComparator: (item1, item2) {
              var firstItem = item1.timeSent;
              var secondItem = item2.timeSent;
              return secondItem!.compareTo(firstItem!);
            },
            useStickyGroupSeparators: true,
            floatingHeader: true,
            order: GroupedListOrder.ASC,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}