import 'dart:convert';
import 'dart:math';
import 'package:get/get.dart';

class ProfileListModel {
  int userId;
  int id;
  String title;
  String body;
  bool isRead;
  int timerDuration;
  late RxInt remainingTime;
  late RxBool isTimerRunning;

  ProfileListModel({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
    this.isRead = false,
    int? timerDuration,
  }) : timerDuration = timerDuration ?? _getRandomTimerDuration() {
    remainingTime = RxInt(this.timerDuration);
    isTimerRunning = false.obs;
  }

  static int _getRandomTimerDuration() {
    final durations = [10, 20, 25];
    return durations[Random().nextInt(durations.length)];
  }

  factory ProfileListModel.fromJson(Map<String, dynamic> json) {
    // Support both API payloads and locally cached payloads
    int timerDur = json.containsKey('timerDuration')
        ? json['timerDuration'] as int
        : _getRandomTimerDuration();

    int remaining = json.containsKey('remainingTime')
        ? (json['remainingTime'] as int)
        : timerDur;

    return ProfileListModel(
      userId: json["userId"] ?? 0,
      id: json["id"] ?? 0,
      title: json["title"] ?? '',
      body: json["body"] ?? '',
      isRead: json["isRead"] ?? false,
      timerDuration: timerDur,
    )..remainingTime.value = remaining;
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'id': id,
      'title': title,
      'body': body,
      'isRead': isRead,
      'timerDuration': timerDuration,
      'remainingTime': remainingTime.value,
    };
  }
}
