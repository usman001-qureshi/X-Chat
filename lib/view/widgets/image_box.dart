
import 'package:flutter/material.dart';

class ImageBox extends StatelessWidget {
  final double height;
  final double width;
  final BoxFit boxFit;
  final String imageUrl;
  const ImageBox({super.key,required this.boxFit,required this.imageUrl,required this.height,required this.width});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      height: height,
      width: width,
      fit: boxFit,
      imageUrl,
    );
  }
}
