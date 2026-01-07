import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

import '../constants.dart';
import '../models/user_model.dart';
import '../providers/authentication_provider.dart';
import '../utilities/global_methods.dart';
import '../widgets/app_bar_back_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool hasSentRequest = false;

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AuthenticationProvider>().userModel;

    final uid = ModalRoute.of(context)?.settings.arguments as String?;

    if (currentUser == null || uid == null) {
      return const Center(child: Text('Error loading data'));
    }

    return Scaffold(
      appBar: AppBar(
        leading: AppBarBackButton(
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('Profile'),
        actions: [
          if (currentUser.uid == uid)
            IconButton(
              onPressed: () async {
                await Navigator.pushNamed(
                  context,
                  Constants.settingsScreen,
                  arguments: uid,
                );
              },
              icon: const Icon(Icons.settings),
            ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: context.read<AuthenticationProvider>().userStream(userID: uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('An error occurred'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('User data not available'));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final userModel = UserModel.fromMap(data);

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 20),
            child: Column(
              children: [
                Center(
                  child: userImageWidget(
                    imageUrl: userModel.image,
                    radius: 60,
                    onTap: () {},
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  userModel.name,
                  style: GoogleFonts.openSans(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                if (currentUser.uid == userModel.uid)
                  Text(
                    userModel.phoneNumber,
                    style: GoogleFonts.openSans(
                        fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                const SizedBox(height: 10),
                if (currentUser.uid == userModel.uid &&
                    userModel.friendRequestsUIDs.isNotEmpty)
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: ElevatedButton(
                      onPressed: () {
                        //navigate to friend requests screen
                        Navigator.pushNamed(
                            context, Constants.friendRequestsScreen);
                      },
                      child: Text(
                        'VIEW FRIEND REQUESTS',
                        style:
                            GoogleFonts.openSans(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                if (currentUser.uid != userModel.uid)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      buildElevatedButton(
                        onPressed: () async {
                          if (userModel.friendsUIDs.contains(currentUser.uid)) {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text(
                                  'Unfriend',
                                  textAlign: TextAlign.center,
                                ),
                                content: Text(
                                  'Are you sure you want to unfriend ${userModel.name}?',
                                  textAlign: TextAlign.center,
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      await context
                                          .read<AuthenticationProvider>()
                                          .removeFriend(friendID: userModel.uid)
                                          .whenComplete(() {
                                        Navigator.pop(context);
                                        setState(() {
                                          hasSentRequest = false;
                                        });
                                        showSnackBar(
                                          context,
                                          'You are no longer friends with ${userModel.name}',
                                        );
                                      });
                                    },
                                    child: const Text('Yes'),
                                  ),
                                ],
                              ),
                            );
                          } else if (hasSentRequest) {
                            await context
                                .read<AuthenticationProvider>()
                                .cancelFriendRequest(friendID: userModel.uid)
                                .whenComplete(() {
                              setState(() {
                                hasSentRequest = false;
                              });
                              showSnackBar(
                                context,
                                'Friend request canceled',
                              );
                            });
                          } else if (userModel.sentFriendRequestsUIDs
                              .contains(currentUser.uid)) {
                            await context
                                .read<AuthenticationProvider>()
                                .acceptFriendRequest(friendID: userModel.uid)
                                .whenComplete(() {
                              setState(() {
                                hasSentRequest = false;
                              });
                              showSnackBar(
                                context,
                                'You are now friends with ${userModel.name}',
                              );
                            });
                          } else {
                            await context
                                .read<AuthenticationProvider>()
                                .sendFriendRequest(friendID: userModel.uid)
                                .whenComplete(() {
                              setState(() {
                                hasSentRequest = true;
                              });
                              showSnackBar(context, 'Friend request sent');
                            });
                          }
                        },
                        label: userModel.friendsUIDs.contains(currentUser.uid)
                            ? 'UNFRIEND'
                            : hasSentRequest
                                ? 'CANCEL FRIEND REQUEST'
                                : userModel.sentFriendRequestsUIDs
                                        .contains(currentUser.uid)
                                    ? 'ACCEPT FRIEND REQUEST'
                                    : 'SEND FRIEND REQUEST',
                        width: MediaQuery.of(context).size.width * 0.4,
                        backgroundColor: Theme.of(context).cardColor,
                        textColor: Theme.of(context).primaryColor,
                      ),
                      if (userModel.friendsUIDs.contains(currentUser.uid))
                        buildElevatedButton(
                          onPressed: () async {
                            // Navigate to the chat screen
                            // Navigate to the chat screen with the folowing arguments
                            //1. friend uid 2. friend name 3. friend image 4. groupId with an empty string
                            Navigator.pushNamed(
                              context,
                              Constants.chatScreen,
                              arguments: {
                                Constants.contactUID: userModel.uid,
                                Constants.contactName: userModel.name,
                                Constants.contactImage: userModel.image,
                                Constants.groupId: '',
                              }
                            );
                          },
                          label: 'Chat',
                          width: MediaQuery.of(context).size.width * 0.4,
                          backgroundColor: Theme.of(context)
                              .buttonTheme
                              .colorScheme!
                              .primary,
                          textColor: Theme.of(context).cardColor,
                        ),
                    ],
                  ),
                const SizedBox(height: 10),
                if (currentUser.uid == userModel.uid &&
                    userModel.friendsUIDs.isNotEmpty)
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: ElevatedButton(
                      onPressed: () {
                        //navigate to friends screen
                        Navigator.pushNamed(context, Constants.friendsScreen);
                      },
                      child: Text(
                        'VIEW FRIENDS',
                        style:
                            GoogleFonts.openSans(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      height: 40,
                      width: 40,
                      child: Divider(
                        color: Colors.grey,
                        thickness: 1,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'About Me',
                      style: GoogleFonts.openSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const SizedBox(
                      height: 40,
                      width: 40,
                      child: Divider(
                        color: Colors.grey,
                        thickness: 1,
                      ),
                    )
                  ],
                ),
                Text(
                  userModel.aboutMe,
                  style: GoogleFonts.openSans(
                      fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildElevatedButton({
    required VoidCallback onPressed,
    required String label,
    required double width,
    required Color backgroundColor,
    required Color textColor,
  }) {
    return SizedBox(
      width: width,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          label.toUpperCase(),
          style: GoogleFonts.openSans(
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
