import 'package:date_format/date_format.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../constants.dart';
import '../models/last_message_model.dart';
import '../providers/authentication_provider.dart';
import '../providers/chat_provider.dart';
import '../utilities/global_methods.dart';

class MychatsScreen extends StatefulWidget {
  const MychatsScreen({super.key});

  @override
  State<MychatsScreen> createState() => _MychatsScreenState();
}

class _MychatsScreenState extends State<MychatsScreen> {
  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthenticationProvider>().userModel!.uid;
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // CupertinoSearchTextField
            CupertinoSearchTextField(
              placeholder: 'Search',
              style: const TextStyle(color: Colors.white),
              onChanged: (value) {
                print(value);
              },
            ),
            // CupertinoSearchTextField

            Expanded(
              child: StreamBuilder<List<LastMessageModel>>(
                stream: context.read<ChatProvider>().getChatsListStream(uid),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Something went wrong'),
                    ); // Center
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    ); // Center
                  }
                  if (snapshot.hasData) {
                    final chatsList = snapshot.data!;
                    return ListView.builder(
                      itemCount: chatsList.length,
                      itemBuilder: (context, index) {
                        final chat = chatsList[index];
                        final dateTime =
                            formatDate(chat.timeSent, [hh, ':', nn, ' ', am]);
                        // check if we sent the last message
                        final isMe = chat.senderUID == uid;
                        // dis the last message correctlty
                        final lastMessage =
                            isMe ? 'You: ${chat.message}' : chat.message;
                        return ListTile(
                          leading: userImageWidget(
                            imageUrl: chat.contactImage,
                            radius: 40, 
                            onTap: (){},
                          ), // CircleAvatar
                          contentPadding: EdgeInsets.zero,
                          title: Text(chat.contactName),
                          subtitle: Text(
                            lastMessage,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(dateTime),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              Constants.chatScreen,
                              arguments: {
                                Constants.contactUID: chat.contactUID,
                                Constants.contactName: chat.contactName,
                                Constants.contactImage: chat.contactImage,
                                Constants.groupId: '',
                              },
                            );
                          },
                        );
                      },
                    );
                  } else {
                    return const Center(
                      child: Text('No chats yet'),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
