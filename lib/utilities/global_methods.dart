import 'dart:io';
import 'package:date_format/date_format.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import 'assets_manager.dart';


// Afficher un SnackBar
void showSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
    ),
  );
}

// Widget pour afficher l'image de l'utilisateur
Widget userImageWidget({
  required String imageUrl,
  required double radius,
  required Function() onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: CircleAvatar(
      radius: radius,
      backgroundColor: Colors.grey[300],
      backgroundImage: imageUrl.isNotEmpty
          ? NetworkImage(imageUrl)
          : AssetImage(AssetsManager.userImage) as ImageProvider,
    ),
  );
}

// Sélectionner une image depuis la galerie ou l'appareil photo
Future<File?> pickImage({
  required bool fromCamera,
  required Function(String) onFail,
}) async {
  try {
    final pickedFile = await ImagePicker().pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
    );

    if (pickedFile == null) {
      onFail('Aucune image sélectionnée');
      return null;
    }

    return File(pickedFile.path);
  } catch (e) {
    onFail(e.toString());
    return null;
  }
}

SizedBox buildDateTime(groupByValue) {
    return SizedBox(
            child: Card(
              elevation: 0.5,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  formatDate(groupByValue.timeSent, [dd, '/', mm, '/', yyyy]),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.openSans(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
  }
