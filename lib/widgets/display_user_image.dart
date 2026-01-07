import 'package:flutter/material.dart';
import 'dart:io';

import '../utilities/assets_manager.dart';

class DisplayUserImage extends StatefulWidget {
  const DisplayUserImage({
    super.key,
    required this.finalFileImage,
    required this.radius,
    required this.onPressed,
  });

  final File? finalFileImage;
  final double radius;
  final VoidCallback onPressed;

  @override
  State<DisplayUserImage> createState() => _DisplayUserImageState();
}

class _DisplayUserImageState extends State<DisplayUserImage> {
  @override
  Widget build(BuildContext context) {
    return widget.finalFileImage == null
        ? Stack(
            children: [
              CircleAvatar(
                radius: widget.radius,
                backgroundImage: const AssetImage(AssetsManager.userImage),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: InkWell(
                  onTap: widget.onPressed,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: Theme.of(context).primaryColor,
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          )
        : Stack(
            children: [
              CircleAvatar(
                radius: widget.radius,
                backgroundImage: FileImage(File(widget.finalFileImage!.path)),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: InkWell(
                  onTap: widget.onPressed,
                  child: const CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.green,
                    child: Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          );
  }
}