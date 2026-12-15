import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import 'package:vidya_app/controller/assignment_resource_controller.dart';
import 'package:vidya_app/routes/app_routes.dart';

class ResourceView extends StatefulWidget {
  const ResourceView({super.key});

  @override
  State<ResourceView> createState() => _ResourceViewState();
}

class _ResourceViewState extends State<ResourceView> {
  final controller = Get.find<AssignmentResourceController>();

  @override
  void initState() {
    super.initState();

    // Fetch resources from all subjects
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchResourcesForAllSubjects(type: 'Assignment');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f7f7),
         appBar: AppBar(
        toolbarHeight: 100,
        backgroundColor: Color(0xFF35419B),
        foregroundColor: Colors.white,
        title: Text("Resources"),
        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            Get.offAllNamed('/dashboard');
          },
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
      ),

      body: Obx(() {
        // Loading
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // Error
        if (controller.errorMessage.value.isNotEmpty &&
            controller.resources.isEmpty) {
          return Center(
            child: Text(
              controller.errorMessage.value,
              textAlign: TextAlign.center,
            ),
          );
        }

        // Empty resources
        if (controller.resources.isEmpty) {
          return const Center(
            child: Text(
              'No resources available',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        // Display all resources
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.resources.length,

          itemBuilder: (context, index) {
            final resource = controller.resources[index];

            final fileName = resource.files.isNotEmpty
                ? resource.files.first.split('/').last
                : '';

            final extension = fileName.contains('.')
                ? fileName.split('.').last.toUpperCase()
                : 'No attachment';

            return GestureDetector(
              onTap: () {
                Get.toNamed(AppRoutes.resourceDetails, arguments: resource.id);
              },

              child: Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),

                child: Row(
                  children: [
                    Container(
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xfff0f1f8),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/subjects.svg',
                          height: 26,
                          width: 26,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            resource.title ?? 'Untitled Resource',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            '${resource.subjectName ?? 'Subject'}  •  $extension',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // const Icon(
                    //   Icons.arrow_forward_ios,
                    //   size: 15,
                    //   color: Colors.grey,
                    // ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
