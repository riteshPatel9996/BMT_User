import 'package:bookmytask/feature/home/models/home_data_model.dart';
import 'package:bookmytask/feature/home/widgets/featured_task_details_mobile.dart';
import 'package:bookmytask/feature/home/widgets/featured_task_details_web.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

class FeaturedTaskModelSheet extends StatelessWidget {
  const FeaturedTaskModelSheet({
    required this.section,
    required this.serviceId,
    this.discount,
    super.key,
  });

  final HomeSectionModel section;
  final int serviceId;
  final String? discount;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
      
      if (isDesktop) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.4,
          ),
          child: IntrinsicHeight(
            child: FeaturedTaskDetailsWeb(
              section: section,
              serviceId: serviceId,
              discount: discount,
              scrollController: ScrollController(),
            ),
          ),
        );
      } else {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: DraggableScrollableSheet(
            initialChildSize: 0.5,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            snap: true,
            snapSizes: const [0.5, 0.7, 0.95],
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: -28,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          width: 48,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: FeaturedTaskDetailsMobile(
                        section: section,
                        serviceId: serviceId,
                        discount: discount,
                        scrollController: scrollController,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        snap: true,
        snapSizes: const [0.5, 0.7, 0.95],
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -28,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      width: 48,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
                    Padding(
                      padding: const EdgeInsets.only(top: 24.0),
                      child: FeaturedTaskDetailsMobile(
                        section: section,
                        serviceId: serviceId,
                        discount: discount,
                        scrollController: scrollController,
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}
