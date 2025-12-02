import 'package:app1/screens/new_detail_screen/controller/new_details_screen_controllers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NewDetailScreen extends StatelessWidget {
  final int id;
  const NewDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final controllers = Get.find<NewDetailsScreenControllers>();

    return Scaffold(
      appBar: AppBar(title: const Text("Detail Screen")),
      body: Obx(() {
        if (controllers.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }
        if (controllers.items.isEmpty) {
          return Center(child: Text("No data found"));
        }
        final profileItem = controllers.items.first;
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "User ID: ${profileItem.userId}",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Title:",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(profileItem.title),
              const SizedBox(height: 12),
              Text(
                "Body:",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(child: Text(profileItem.body)),
              ),
            ],
          ),
        );
      }),
    );
  }
}
