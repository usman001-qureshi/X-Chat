import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';

class FadeInAnimation extends StatelessWidget {
  final Widget child;
  final int milliSeconds;

  const FadeInAnimation({
    super.key,
    required this.milliSeconds,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return FadeInLeft(
      duration: Duration(milliseconds: milliSeconds),
      child: child,
    );
  }
}
