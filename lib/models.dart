import 'package:flutter/material.dart';

class AppUser {
  int _id = 0; // 0 = not saved in the database yet
  String _name = '';
  String _headline = '';
  String _bio = '';
  String _phone = '';
  String _email = '';
  List<String> _offered = [];
  List<String> _wanted = [];
  Color _avatarColor = const Color(0xFFFFD8B4);

  AppUser({
    int id = 0,
    String name = '',
    String headline = '',
    String bio = '',
    String phone = '',
    String email = '',
    List<String> offered = const [],
    List<String> wanted = const [],
    Color avatarColor = const Color(0xFFFFD8B4),
  }) {
    _id = id;
    _name = name;
    _headline = headline;
    _bio = bio;
    _phone = phone;
    _email = email;
    _offered = List<String>.from(offered);
    _wanted = List<String>.from(wanted);
    _avatarColor = avatarColor;
  }

  int get id => _id;
  set id(int value) => _id = value;

  String get name => _name;
  set name(String value) => _name = value;

  String get headline => _headline;
  set headline(String value) => _headline = value;

  String get bio => _bio;
  set bio(String value) => _bio = value;

  String get phone => _phone;
  set phone(String value) => _phone = value;

  String get email => _email;
  set email(String value) => _email = value;

  List<String> get offered => _offered;
  set offered(List<String> value) => _offered = List<String>.from(value);

  List<String> get wanted => _wanted;
  set wanted(List<String> value) => _wanted = List<String>.from(value);

  Color get avatarColor => _avatarColor;
  set avatarColor(Color value) => _avatarColor = value;

  // "Alex Morgan" -> "Alex"
  String get firstName {
    return _name.trim().split(' ')[0];
  }

  // "Alex Morgan" -> "AM", "Sara" -> "S"
  String get initials {
    if (_name.trim().isEmpty) return '?';
    List<String> parts = _name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  // skills the other person offers that I want
  List<String> learnableFrom(AppUser other) {
    List<String> result = [];
    for (String skill in other.offered) {
      if (_wanted.contains(skill)) {
        result.add(skill);
      }
    }
    return result;
  }

  // skills I offer that the other person wants
  List<String> teachableTo(AppUser other) {
    List<String> result = [];
    for (String skill in _offered) {
      if (other.wanted.contains(skill)) {
        result.add(skill);
      }
    }
    return result;
  }
}

class Swap {
  int _id = 0;
  AppUser _otherUser = AppUser();
  String _skillToLearn = '';
  String _skillToTeach = '';
  String _status = 'Pending'; // 'Pending', 'Accepted' or 'Declined'
  bool _received = false; // true = sent to me, false = I sent it

  Swap({
    int id = 0,
    required AppUser otherUser,
    required String skillToLearn,
    required String skillToTeach,
    required String status,
    required bool received,
  }) {
    _id = id;
    _otherUser = otherUser;
    _skillToLearn = skillToLearn;
    _skillToTeach = skillToTeach;
    _status = status;
    _received = received;
  }

  int get id => _id;
  set id(int value) => _id = value;

  AppUser get otherUser => _otherUser;
  set otherUser(AppUser value) => _otherUser = value;

  String get skillToLearn => _skillToLearn;
  set skillToLearn(String value) => _skillToLearn = value;

  String get skillToTeach => _skillToTeach;
  set skillToTeach(String value) => _skillToTeach = value;

  String get status => _status;
  set status(String value) => _status = value;

  bool get received => _received;
  set received(bool value) => _received = value;
}

// The user who is logged in right now.
// Login / Sign up set it, Log out resets it.
AppUser currentUser = AppUser();
