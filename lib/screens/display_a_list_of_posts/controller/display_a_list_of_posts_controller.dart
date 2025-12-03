import "dart:async";
import "dart:convert";

import "package:app1/models/display_a_list_of_posts_model.dart";
import "package:flutter/material.dart";
import "package:get/get.dart";
import "package:http/http.dart" as http;
import "package:app1/Utils/Urls.dart";
import 'package:shared_preferences/shared_preferences.dart';
// import './Utils/';

class display_a_list_of_post_constroller extends GetxController {
  var items = <ProfileListModel>[].obs;
  var isLoading = false.obs;
  Map<int, Timer?> timers = {};

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    try {
      final cached = await _loadCache();
      if (cached != null && cached.isNotEmpty) {
        items.value = cached;
        isLoading(false);
      } else {
        isLoading(true);
      }

      var res = await http.get(Uri.parse(ApiConstants.GetPostList));

      switch (res.statusCode) {
        case 200:
          List data = jsonDecode(res.body);
          final fresh = data.map((e) => ProfileListModel.fromJson(e)).toList();

          bool changed = _isDifferentList(items, fresh);

          if (changed) {
            items.value = fresh;
            await _saveCache(fresh);
          }
          break;

        case 404:
          debugPrint("❌ Error: Post not found (404)");
          break;

        case 408:
          debugPrint("⏳ Error: Request Timeout (408)");
          break;

        case 429:
          debugPrint("⛔ Error: Too Many Requests (429)");
          break;

        case 500:
          debugPrint("💥 Error: Internal Server Error (500)");
          break;

        default:
          debugPrint("⚠ Error: Unexpected Status Code ${res.statusCode}");
      }
    } catch (e) {
      debugPrint("🔥 Exception: $e");
    } finally {
      isLoading(false);
    }
  }

  bool _isDifferentList(
    RxList<ProfileListModel> current,
    List<ProfileListModel> fresh,
  ) {
    if (current.length != fresh.length) return true;
    for (int i = 0; i < current.length; i++) {
      if (current[i].id != fresh[i].id) return true;
      if (current[i].title != fresh[i].title) return true;
      if (current[i].body != fresh[i].body) return true;
    }
    return false;
  }

  Future<List<ProfileListModel>?> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('cached_posts');
      if (raw == null) return null;
      List data = jsonDecode(raw);
      return data.map((e) => ProfileListModel.fromJson(e)).toList();
    } catch (e) {
      return null;
    }
  }

  Future<void> _saveCache(List<ProfileListModel> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = list.map((e) => e.toJson()).toList();
      await prefs.setString('cached_posts', jsonEncode(jsonList));
    } catch (e) {
      // ignore
    }
  }

  void markAsRead(int index) {
    if (index >= 0 && index < items.length) {
      items[index].isRead = true;
      pauseTimer(index);
      items.refresh();
      // Persist read state
      _saveCache(items.toList());
    }
  }

  void startTimer(int index) {
    if (index >= 0 && index < items.length) {
      final item = items[index];

      timers[index]?.cancel();

      item.isTimerRunning.value = true;

      timers[index] = Timer.periodic(Duration(seconds: 1), (timer) {
        if (item.remainingTime.value > 0) {
          item.remainingTime.value--;
        } else {
          timer.cancel();
          item.isTimerRunning.value = false;
          timers[index] = null;
        }
      });
    }
  }

  // Pause timer for an item
  void pauseTimer(int index) {
    if (index >= 0 && index < items.length) {
      final item = items[index];
      timers[index]?.cancel();
      item.isTimerRunning.value = false;
      timers[index] = null;
    }
  }

  // Resume timer for an item
  void resumeTimer(int index) {
    if (index >= 0 && index < items.length) {
      final item = items[index];
      if (item.remainingTime.value > 0 && !item.isTimerRunning.value) {
        startTimer(index);
      }
    }
  }

  @override
  void onClose() {
    for (var timer in timers.values) {
      timer?.cancel();
    }
    super.onClose();
  }
}
