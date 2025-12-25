import 'package:flutter/material.dart';

/// A base ViewModel class for all screens and independent widgets to implement.
abstract class ViewModel extends ChangeNotifier {
  bool loading = false;

  void showLoading() {
    loading = true;
    notifyListeners();
  }

  void hideLoading() {
    loading = false;
    notifyListeners();
  }
}

extension ValueNotifierExtension<T> on ValueNotifier<List<T>> {
  void add(T value) {
    final list = this.value;
    list.add(value);
    this.value = list;
  }

  void remove(T value) {
    final list = this.value;
    list.remove(value);
    this.value = list;
  }
}
