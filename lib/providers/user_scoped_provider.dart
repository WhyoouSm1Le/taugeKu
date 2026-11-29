import 'package:flutter/foundation.dart';

abstract class UserScopedProvider extends ChangeNotifier {
  String? _userId;

  String? get userId => _userId;

  void setUser(String? newUserId) {
    if (newUserId == _userId) return;
    _userId = newUserId;
    onUserChanged(newUserId);
  }

  @protected
  void onUserChanged(String? newUserId);
}