import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:image_cropper/image_cropper.dart';

import 'package:provider/provider.dart';

import '../../constants.dart';
import '../models/user_model.dart';
import '../providers/authentication_provider.dart';
import '../utilities/global_methods.dart';
import '../widgets/app_bar_back_button.dart';
import '../widgets/display_user_image.dart';

class UserInformationScreen extends StatefulWidget {
  const UserInformationScreen({super.key});

  @override
  State<UserInformationScreen> createState() => _UserInformationScreenState();
}

class _UserInformationScreenState extends State<UserInformationScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;

  File? finalFileImage;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void selectImage(bool fromCamera) async {
    finalFileImage = await pickImage(
      fromCamera: fromCamera,
      onFail: (String message) {
        showSnackBar(context, message);
      },
    );

    if (finalFileImage != null) {
      cropImage(finalFileImage!.path);
    }
  }

  void cropImage(String filePath) async {
    if (filePath.isNotEmpty) {
      CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: filePath,
        maxHeight: 800,
        maxWidth: 800,
        compressQuality: 90,
      );

      if (croppedFile != null) {
        setState(() {
          finalFileImage = File(croppedFile.path);
        });
      }
    }
  }

  void _saveUserInfo() async {
    setState(() {
      _isLoading = true;
    });
    // Code pour sauvegarder les informations utilisateur
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _isLoading = false;
    });
  }

  void showBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height / 5,
        child: Column(
          children: [
            ListTile(
              onTap: () {
                selectImage(false);
                Navigator.of(context).pop();
              },
              leading: const Icon(Icons.image),
              title: const Text('From Gallery'),
            ),
            ListTile(
              onTap: () {
                selectImage(true);
                Navigator.of(context).pop();
              },
              leading: const Icon(Icons.camera),
              title: const Text('From Camera'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthenticationProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: AppBarBackButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        centerTitle: true,
        title: const Text('User Information'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: Column(
            children: [
              DisplayUserImage(
                  finalFileImage: finalFileImage,
                  radius: 60,
                  onPressed: () {
                    showBottomSheet();
                  }),
              const SizedBox(height: 30),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'Entrez votre nom',
                  labelText: 'Entrez votre nom',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : () {
                  if (_nameController.text.isEmpty ||
                      _nameController.text.length < 3) {
                    showSnackBar(context, 'Please enter your name');
                    return;
                  }
                  saveUserDataToFireStore();
                },
                child: _isLoading
                    ? const SpinKitRing(
                  color: Colors.white,
                  size: 20.0,
                  lineWidth: 4,
                )
                    : const Text('Sauvegarder'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void saveUserDataToFireStore() async {
    final authProvider = context.read<AuthenticationProvider>();

    UserModel userModel = UserModel(
      uid: authProvider.uid!,
      name: _nameController.text.trim(),
      phoneNumber: authProvider.phoneNumber!,
      image: '',
      token: '',
      aboutMe: "Hey there, I'm using lekeo",
      lastSeen: '',
      createdAt: '',
      isOnline: true,
      friendsUIDs: [],
      friendRequestsUIDs: [],
      sentFriendRequestsUIDs: [],
    );

    setState(() {
      _isLoading = true;
    });

    authProvider.saveUserDataToFireStore(
      userModel: userModel,
      fileImage: finalFileImage,
      onSuccess: () async {
        showSnackBar(context, 'User data saved successfully');
        await authProvider.saveUserDataToSharedPreferences();
        navigateToHomeScreen();
      },
      onFail: (String error) async {
        showSnackBar(context, 'Failed to save user data: $error');
      },
    );

    setState(() {
      _isLoading = false;
    });
  }

  void navigateToHomeScreen() {
    Navigator.of(context).pushReplacementNamed(Constants.homeScreen);
  }
}