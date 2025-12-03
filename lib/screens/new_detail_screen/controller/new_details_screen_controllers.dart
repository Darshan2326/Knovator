import "dart:convert";

import "package:app1/models/display_a_list_of_posts_model.dart";
import "package:flutter/widgets.dart";
import "package:get/get.dart";
import "package:http/http.dart" as http;
import "package:app1/Utils/Urls.dart";
// import './Utils/';

class NewDetailsScreenControllers extends GetxController {
  var items = <ProfileListModel>[].obs;
  var isLoading = false.obs;

  // NewDetailsScreenControllers(int id);

  // static String GetPostList = Apis.GetPostList;
  Future<void> fetchProfile(int id) async {
    try {
      isLoading(true);

      var res = await http.get(Uri.parse("${ApiConstants.NewDetailsPost}$id"));

      debugPrint("URL >>>>>>> ${ApiConstants.NewDetailsPost}$id");
      debugPrint("Status Code: ${res.statusCode}");
      debugPrint("Response Body: ${res.body}");

      switch (res.statusCode) {
        case 200:
          Map<String, dynamic> data = jsonDecode(res.body);
          items.value = [ProfileListModel.fromJson(data)];
          debugPrint("Items loaded: ${items.length}");
          break;

        case 404:
          debugPrint("❌ Post not found (404)");
          break;

        case 408:
          debugPrint("⏳ Request Timeout (408)");
          break;

        case 429:
          debugPrint("🚫 Too Many Requests (429)");
          break;

        case 500:
          debugPrint("💥 Internal Server Error (500)");
          break;

        default:
          debugPrint("⚠ Unexpected Error: Status ${res.statusCode}");
      }
    } catch (e) {
      debugPrint("🔥 Exception: $e");
    } finally {
      isLoading(false);
    }
  }
}
