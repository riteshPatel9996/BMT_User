import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/widgets/common_model_sheet.dart';
import '../providers/add_task_provider.dart';

class ChooseSpaceModelSheetWidget extends ConsumerStatefulWidget {
  ChooseSpaceModelSheetWidget({required this.heading, super.key});
  String heading;

  @override
  ConsumerState<ChooseSpaceModelSheetWidget> createState() =>
      _ChooseSpaceModelSheetWidgetState();
}

class _ChooseSpaceModelSheetWidgetState
    extends ConsumerState<ChooseSpaceModelSheetWidget> {
  int currentStep = 1;
  final ScrollController _scrollController = ScrollController();

  final List<String> houseTypes = [
    "Apartment",
    "Independent house",
    "Enterprise solutions"
  ];
  final List<String> furnishedOptions = ["Furnished", "Unfurnished"];
  final List<Map<String, dynamic>> roomOptions = [
    {"size": "1 BHK", "price": 800, "originalPrice": 1000},
    {"size": "2 BHK", "price": 1000, "originalPrice": 1200},
    {"size": "3 BHK", "price": 1200, "originalPrice": 1400},
    {"size": "4 BHK", "price": 1500, "originalPrice": 1800},
  ];

  final List<Map<String, dynamic>> homeSqOptions = [
    {"size": "Under 1200 sq. ft.", "price": 1000, "originalPrice": 1200},
    {"size": "1200 - 2000 sq. ft.", "price": 1000, "originalPrice": 1200},
    {"size": "2001 - 3000 sq. ft.", "price": 1000, "originalPrice": 1200},
    {"size": "3001 - 4000 sq. ft.", "price": 1000, "originalPrice": 1200},
    {"size": "4001 - 5000 sq. ft.", "price": 1000, "originalPrice": 1200},
    {"size": "5001 - 6000 sq. ft.", "price": 1000, "originalPrice": 1200},
    {"size": "6001 - 7500 sq. ft.", "price": 1000, "originalPrice": 1200},
  ];

  final List<Map<String, dynamic>> sizeOptions = [
    {
      "title": "Small",
      "description": "Under 500 sq. ft.",
      "price": 1000,
      "originalPrice": 1200
    },
    {
      "title": "Medium",
      "description": "Under 1500 sq. ft.",
      "price": 1000,
      "originalPrice": 1200
    },
    {
      "title": "Big",
      "description": "Under 3000 sq. ft.",
      "price": 1000,
      "originalPrice": 1200
    },
    {
      "title": "Large",
      "description": "Under 5000 sq. ft.",
      "price": 1000,
      "originalPrice": 1200
    },
  ];
  final List<Map<String, dynamic>> services = [
    {"service": "Vacuuming service", "price": 150, "originalPrice": 120},
    {"service": "Window cleaning", "price": 150, "originalPrice": 120},
    {"service": "Fridge cleaning", "price": 150, "originalPrice": 120},
    {"service": "Shampooing service", "price": 150, "originalPrice": 120},
    {"service": "Washroom cleaning", "price": 150, "originalPrice": 120},
    {"service": "Kitchen cleaning", "price": 150, "originalPrice": 120}
  ];

  void nextStep() {
    if (currentStep < 6) {
      setState(() {
        currentStep++;
      });
      _scrollController.animateTo(
        _scrollController.offset + 100,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void previousStep() {
    if (currentStep > 1) {
      setState(() {
        currentStep--;
      });
      _scrollController.animateTo(
        _scrollController.offset - 100,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskData = ref.watch(addTaskProvider);
    return SizedBox(
      height:
          currentStep == 6 ? MediaQuery.of(context).size.height * 0.85 : null,
      child: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.heading,
                      style: appTextTheme.titleMedium
                          ?.copyWith(color: AppColors.secondary)),
                  verticalSpaceMoreThanRegular,
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: const Color(0xffF2F2F2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (currentStep == 1)
                          _buildSelection("Choose your space", houseTypes,
                              (value) {
                            ref.read(addTaskProvider.notifier).state =
                                taskData.copyWith(houseType: value);
                            nextStep();
                          }),
                        if (currentStep == 2)
                          _buildSelection(
                              "Tell us about your space", furnishedOptions,
                              (value) {
                            ref.read(addTaskProvider.notifier).state =
                                taskData.copyWith(yourSpace: value);
                            nextStep();
                          }),
                        if (currentStep == 3)
                          _buildSelection("Number of rooms", roomOptions,
                              (value) {
                            ref.read(addTaskProvider.notifier).state =
                                taskData.copyWith(rooms: value);
                            nextStep();
                          }),
                        if (currentStep == 4)
                          _buildSelection(
                              "Sq. footage of your home", homeSqOptions,
                              (value) {
                            ref.read(addTaskProvider.notifier).state =
                                taskData.copyWith(homeSq: value);
                            nextStep();
                          }),
                        if (currentStep == 5)
                          _buildSelection("Tell us more", sizeOptions, (value) {
                            ref.read(addTaskProvider.notifier).state =
                                taskData.copyWith(sqSize: value);
                            nextStep();
                          }),
                        if (currentStep == 6)
                          _buildSelection(
                              "Optional add-ons \nto enhance your task",
                              services, (selectedService) {
                            final updatedServices =
                                List<String>.from(taskData.services ?? []);

                            if (updatedServices.contains(selectedService)) {
                              updatedServices.remove(selectedService);
                            } else {
                              updatedServices.add(selectedService);
                            }

                            ref.read(addTaskProvider.notifier).state =
                                taskData.copyWith(services: updatedServices);
                          }),
                      ],
                    ),
                  ),
                  verticalSpaceMoreThanRegular,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (currentStep > 1)
                        IconButton(
                          icon: const Icon(Icons.keyboard_arrow_left,
                              size: 28, color: Colors.black54),
                          onPressed: previousStep,
                        ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: List.generate(6, (index) {
                              bool isActive = index + 1 <= currentStep;
                              return Row(
                                children: [
                                  Icon(
                                    Icons.radio_button_checked,
                                    size: 16,
                                    color: isActive
                                        ? Colors.orange
                                        : const Color(0xffEBEBEB),
                                  ),
                                  if (index != 5)
                                    Container(
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 4),
                                      width: 40,
                                      height: 2,
                                      color: const Color(0xffD9D9D9),
                                    ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                      if (currentStep < 6 && currentStep > 1)
                        IconButton(
                          icon: const Icon(Icons.keyboard_arrow_right,
                              size: 28, color: Colors.black54),
                          onPressed: nextStep,
                        ),
                    ],
                  ),
                  (currentStep == 6)
                      ? verticalSpaceRegular
                      : const SizedBox.shrink()
                ],
              ),
            ),
          ),
          if (currentStep == 6)
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    print("Task Completed: ${taskData.toJson()}");
                    ref.invalidate(addTaskProvider);
                    Navigator.pop(context);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => CommonBottomSheet(
                        child: HomeScanProModelSheetWidget(
                          heading: "Home scan pro",
                        ),
                        //Express Cleaning
                      ),
                    );
                  },
                  child: Text("Add task",
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: Colors.white)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSelection(
      String title, List<dynamic> options, Function(String) onSelect) {
    final taskData = ref.watch(addTaskProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: appTextTheme.titleMedium),
        if (currentStep == 6) ...[
          verticalSpaceSmall,
          Text(
            "Prebook and save 25%",
            style:
                appTextTheme.bodyMedium?.copyWith(color: AppColors.secondary),
          )
        ],
        verticalSpaceRegular,
        ...options.map((option) {
          final bool isSizeOption =
              option is Map<String, dynamic> && option.containsKey('title');
          final bool isServiceOption =
              option is Map<String, dynamic> && option.containsKey('service');
          final bool isHomeSqOption =
              option is Map<String, dynamic> && option.containsKey('size');
          final String displayText = isServiceOption
              ? option['service']
              : isSizeOption
                  ? option['title']
                  : isHomeSqOption
                      ? option['size']
                      : option;

          bool isSelected = false;
          switch (currentStep) {
            case 1:
              isSelected = taskData.houseType == displayText;
              break;
            case 2:
              isSelected = taskData.yourSpace == displayText;
              break;
            case 3:
              isSelected = taskData.rooms == displayText;
              break;
            case 4:
              isSelected = taskData.homeSq == displayText;
              break;
            case 5:
              isSelected = taskData.sqSize == displayText;
              break;
            case 6:
              isSelected = taskData.services == displayText;
              break;
          }

          return GestureDetector(
            onTap: isServiceOption
                ? null
                : () {
                    switch (currentStep) {
                      case 1:
                        ref.read(addTaskProvider.notifier).state =
                            taskData.copyWith(houseType: displayText);
                        break;
                      case 2:
                        ref.read(addTaskProvider.notifier).state =
                            taskData.copyWith(yourSpace: displayText);
                        break;
                      case 3:
                        ref.read(addTaskProvider.notifier).state =
                            taskData.copyWith(rooms: displayText);
                        break;
                      case 4:
                        ref.read(addTaskProvider.notifier).state =
                            taskData.copyWith(homeSq: displayText);
                        break;
                      case 5:
                        ref.read(addTaskProvider.notifier).state =
                            taskData.copyWith(sqSize: displayText);
                        break;
                    }
                    onSelect(displayText);
                  },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: isServiceOption
                    ? Colors.white
                    : isSelected
                        ? AppColors.secondary
                        : Colors.white,
                border: Border.all(color: const Color(0xffCACACA)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayText,
                        style: appTextTheme.titleSmall?.copyWith(
                          color: isServiceOption
                              ? AppColors.primary
                              : isSelected
                                  ? Colors.white
                                  : AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (isServiceOption)
                        Row(
                          children: [
                            Text(
                              '₹${option['originalPrice']}',
                              style: appTextTheme.titleSmall?.copyWith(
                                decoration: TextDecoration.lineThrough,
                                color: isServiceOption
                                    ? AppColors.secondary
                                    : isSelected
                                        ? Colors.white.withOpacity(.6)
                                        : AppColors.secondary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '₹${option['price']}',
                              style: appTextTheme.titleSmall?.copyWith(
                                color: isServiceOption
                                    ? AppColors.primary
                                    : isSelected
                                        ? Colors.white
                                        : AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      if (isSizeOption)
                        Text(
                          option['description'],
                          style: appTextTheme.bodySmall?.copyWith(
                            color: isSelected
                                ? Colors.white.withOpacity(.6)
                                : AppColors.secondary,
                          ),
                        ),
                    ],
                  ),
                  if (isServiceOption)
                    GestureDetector(
                      onTap: () {
                        final currentServices =
                            List<String>.from(taskData.services ?? []);
                        if (currentServices.contains(displayText)) {
                          currentServices.remove(displayText);
                        } else {
                          currentServices.add(displayText);
                        }
                        ref.read(addTaskProvider.notifier).state =
                            taskData.copyWith(services: currentServices);
                      },
                      child: Container(
                        width: 97.sp,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: (taskData.services ?? []).contains(displayText)
                              ? const Color(0xffEBEBEB)
                              : AppColors.secondary,
                        ),
                        child: Center(
                          child: Text(
                            (taskData.services ?? []).contains(displayText)
                                ? "Added"
                                : 'Add to task',
                            style: appTextTheme.titleSmall?.copyWith(
                              color: (taskData.services ?? [])
                                      .contains(displayText)
                                  ? AppColors.secondary
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (isSizeOption || isHomeSqOption)
                    Row(
                      children: [
                        Text(
                          '₹${option['originalPrice']}',
                          style: appTextTheme.titleSmall?.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: isSelected
                                ? Colors.white.withOpacity(.6)
                                : AppColors.secondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '₹${option['price']}',
                          style: appTextTheme.titleSmall?.copyWith(
                            color:
                                isSelected ? Colors.white : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class HomeScanProModelSheetWidget extends ConsumerStatefulWidget {
  HomeScanProModelSheetWidget({required this.heading, super.key});
  String heading;

  @override
  ConsumerState<HomeScanProModelSheetWidget> createState() =>
      _HomeScanModelSheetWidgetState();
}

class _HomeScanModelSheetWidgetState
    extends ConsumerState<HomeScanProModelSheetWidget> {
  String? selectedOption;
  bool showOthersInfo = false;

  final List<Map<String, dynamic>> roomOptions = [
    {"size": "1 BHK", "price": 1000, "originalPrice": 1200},
    {"size": "2 BHK", "price": 1000, "originalPrice": 1200},
    {"size": "3 BHK", "price": 1000, "originalPrice": 1200},
    {"size": "4 BHK", "price": 1000, "originalPrice": 1200},
    {"size": "5 BHK", "price": 1000, "originalPrice": 1200},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * .65,
      child: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.heading,
                      style: appTextTheme.titleMedium
                          ?.copyWith(color: AppColors.secondary)),
                  verticalSpaceMoreThanRegular,
                  Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: const Color(0xffF2F2F2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Choose your space",
                            style: appTextTheme.titleMedium,
                          ),
                          verticalSpaceRegular,
                          ...roomOptions
                              .map((option) => _buildOptionTile(option)),
                          _buildOthersOption(),
                        ],
                      )),
                  verticalSpaceLarge,
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => CommonBottomSheet(
                        child: HomeScanModelSheetWidget(
                          heading: "Home scan pro",
                        ),
                        //Express Cleaning
                      ),
                    );
                  },
                  child: Text("Add task",
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: Colors.white)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionTile(Map<String, dynamic> option) {
    bool isSelected = selectedOption == option['size'];

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedOption = option['size'];
          showOthersInfo = false;
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: isSelected ? AppColors.secondary : Colors.white,
          border: Border.all(color: const Color(0xffCACACA)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              option['size'],
              style: appTextTheme.titleSmall?.copyWith(
                color: isSelected ? Colors.white : AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              children: [
                Text(
                  '₹${option['originalPrice']}',
                  style: appTextTheme.titleSmall?.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: isSelected ? Color(0xffCACACA) : AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '₹${option['price']}',
                  style: appTextTheme.titleSmall?.copyWith(
                    color: isSelected ? Colors.white : AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOthersOption() {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedOption = 'Others';
          showOthersInfo = true;
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: showOthersInfo ? const Color(0xFF666666) : Colors.white,
          border: Border.all(color: const Color(0xffCACACA)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Others',
                  style: appTextTheme.titleSmall?.copyWith(
                    color: showOthersInfo ? Colors.white : AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                showOthersInfo
                    ? Text(
                        '₹150',
                        style: appTextTheme.titleSmall?.copyWith(
                          color: const Color(0xffCACACA),
                        ),
                      )
                    : const SizedBox.shrink(),
              ],
            ),
            if (showOthersInfo) ...[
              verticalSpaceTiny,
              Text(
                'An inspection visit will first be conducted.',
                style: appTextTheme.bodySmall?.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class HomeScanModelSheetWidget extends ConsumerStatefulWidget {
  HomeScanModelSheetWidget({required this.heading, super.key});
  String heading;

  @override
  ConsumerState<HomeScanModelSheetWidget> createState() =>
      _HomesScanModelSheetWidgetState();
}

class _HomesScanModelSheetWidgetState
    extends ConsumerState<HomeScanModelSheetWidget> {
  int currentStep = 1;
  final GlobalKey<FormState> _key = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();
  String? selectedHouseType;
  final TextEditingController _otherController = TextEditingController();
  final TextEditingController _SqFeet = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool isKeyboardVisible = false;

  final List<String> houseTypes = [
    "Apartment",
    "Independent House / Bungalow",
    "Office / Enterprise Premises",
    "Stores",
    "Others"
  ];

  final List<String> activities = [
    "Lighting & Scene",
    "Safety & Security",
    "Curtain & Appliances",
    "HVAC",
    "Home Theater & AV"
  ];

  @override
  void initState() {
    super.initState();
    // Listen for focus changes on both text fields
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    // If either text field is focused, ensure it's visible
    if (_focusNode.hasFocus) {
      // Add a short delay to allow the keyboard to appear
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          // Calculate the position to scroll to
          double scrollTo = _scrollController.position.maxScrollExtent;

          // Scroll to position
          _scrollController.animateTo(
            scrollTo,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _scrollController.dispose();
    _otherController.dispose();
    _SqFeet.dispose();
    super.dispose();
  }

  void nextStep() {
    if (currentStep < 3) {
      setState(() {
        currentStep++;
      });
    }
  }

  void previousStep() {
    if (currentStep > 1) {
      setState(() {
        currentStep--;
      });
    }
  }

  // @override
  // void dispose() {
  //   _focusNode.dispose();
  //   _scrollController.dispose();
  //   _otherController.dispose();
  //   super.dispose();
  // }
  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    isKeyboardVisible = keyboardHeight > 0;

    return Container(
      height: isKeyboardVisible
          ? MediaQuery.of(context).size.height * 0.9  // More space when keyboard is visible
          : (currentStep == 2 ? MediaQuery.of(context).size.height * 0.5 : MediaQuery.of(context).size.height * 0.75),
      child: Stack(
        children: [
          Positioned.fill(
          bottom: 70,
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.only(
                bottom: isKeyboardVisible ? keyboardHeight + 100 : 100, // Add extra padding when keyboard is visible
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Home automation",
                      style: appTextTheme.titleMedium
                          ?.copyWith(color: AppColors.secondary),
                    ),
                    verticalSpaceSmall,
                    Text("Book your free demo!",
                        style: appTextTheme.titleMedium
                            ?.copyWith(color: AppColors.primary)),
                    verticalSpaceSmall,
                    Text(
                      "Get a tailored automation solution for your needs. ",
                      style: appTextTheme.displaySmall
                          ?.copyWith(color: AppColors.secondary),
                    ),
                    verticalSpaceSmall,
                    Text(
                      "Our experts will assess your requirements and recommend the best products to transform your space into a Smart Home.",
                      style: appTextTheme.displaySmall
                          ?.copyWith(color: AppColors.secondary),
                    ),
                    verticalSpaceMoreThanRegular,
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: const Color(0xffF2F2F2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (currentStep == 1)
                            _buildSelection("Choose your space", houseTypes,
                                (value) {
                              setState(() {
                                selectedHouseType = value;
                              });
                            }),
                          if (currentStep == 2)
                            _buildSelection(
                                "Help us with the area of your premises",
                                [],
                                (p0) {}),
                          if (currentStep == 3)
                            _buildSelection("You want to control and automate which activities?", activities,
                                    (value) {
                                  setState(() {
                                    selectedHouseType = value;
                                  });
                                }),
                        ],
                      ),
                    ),
                    verticalSpaceMoreThanRegular,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        bool isActive = index + 1 <= currentStep;
                        return Row(
                          children: [
                            Icon(
                              Icons.radio_button_checked,
                              size: 16,
                              color: isActive
                                  ? Colors.orange
                                  : const Color(0xffEBEBEB),
                            ),
                            if (index != 2)
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: 40,
                                height: 2,
                                color: const Color(0xffD9D9D9),
                              ),
                          ],
                        );
                      }),
                    ),
                    verticalSpaceLarge
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: () {
                      if (_key.currentState != null &&
                          _key.currentState!.validate()) {
                        if (currentStep == 1) {
                          if (selectedHouseType == null) {
                            return;
                          }
                          if (selectedHouseType == "Others" &&
                              _otherController.text.trim().isEmpty) {
                            return;
                          }
                        }
                        if (currentStep == 3) {
                          Navigator.pop(context);
                          return;
                        }
                        nextStep();
                      }
                    },
                    child: Text(
                      (currentStep == 3) ? "Add task" : "Proceed",
                      style: appTextTheme.bodyMedium,
                    ))),

          )
        ],
      ),
    );
  }

  Widget _buildSelection(
      String title, List<dynamic> options, Function(String) onSelect) {
    return Form(
      key: _key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: appTextTheme.titleMedium),
          verticalSpaceRegular,
          if (currentStep == 2)
            TextFormField(
              focusNode: _focusNode,
              style: appTextTheme.headlineSmall?.copyWith(
                color: AppColors.secondary,
              ),

              minLines: 1,
              maxLines: 4,
              controller: _SqFeet,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter the area';
                }
                return null;
              },
              decoration: InputDecoration(
                contentPadding: EdgeInsets.zero,
                hintText: "Enter your area in Square Feet",
                hintStyle: appTextTheme.headlineSmall?.copyWith(
                  color: AppColors.secondary,
                ),
                suffixText: "sq. ft.",
                enabledBorder: const UnderlineInputBorder(
                  borderSide:
                  BorderSide(color: Color(0xffCACACA)),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide:
                  BorderSide(color: Color(0xffCACACA)),
                ),
                errorBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                ),
                focusedErrorBorder: const UnderlineInputBorder(
                    borderSide:
                    BorderSide(color: Color(0xffCACACA))),
                disabledBorder: const UnderlineInputBorder(
                  borderSide:
                  BorderSide(color: Color(0xffCACACA)),
                ),
              ),
            ),
          if (currentStep != 2)
            ...options.map((option) {
              final String displayText = option;
              bool isSelected = selectedHouseType == displayText;

              return GestureDetector(
                onTap: () {
                  onSelect(displayText);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color:  (currentStep == 3 && isSelected) ?AppColors.secondary :Colors.white,
                    border: Border.all(
                        color: isSelected
                            ? (currentStep == 3 )? Color(0xffCACACA): AppColors.primary
                            : const Color(0xffCACACA)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (currentStep == 3) ...[
                            Icon(isSelected
                                ? Icons.check_circle_outline
                                : Icons.circle_outlined,
                              color:
                              (currentStep == 3 && isSelected) ? Colors.white :
                                  const Color(0xffCACACA)
                            ),
                            horizontalSpaceSmall,
                          ],
                          Text(
                            displayText,
                            style: appTextTheme.titleSmall?.copyWith(
                              color:(currentStep == 3 && isSelected )? Colors.white:  AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (selectedHouseType == "Others" &&
                          isSelected == true)
                        TextFormField(
                          focusNode: _focusNode,
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.secondary,
                          ),
                          minLines: 1,
                          maxLines: 4,
                          controller: _otherController,
                          validator: (value) {
                            if (selectedHouseType == "Others" &&
                                (value == null || value.trim().isEmpty)) {
                              return 'Please tell us more about your space';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.zero,
                            hintText: "Tell us more",
                            hintStyle: appTextTheme.headlineSmall?.copyWith(
                              color: AppColors.secondary,
                            ),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide:
                                  BorderSide(color: Color(0xffCACACA)),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide:
                                  BorderSide(color: Color(0xffCACACA)),
                            ),
                            errorBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.red),
                            ),
                            focusedErrorBorder: const UnderlineInputBorder(
                                borderSide:
                                    BorderSide(color: Color(0xffCACACA))),
                            disabledBorder: const UnderlineInputBorder(
                              borderSide:
                                  BorderSide(color: Color(0xffCACACA)),
                            ),
                          ),
                        )
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}


// class HomeScanModelSheetWidget extends ConsumerStatefulWidget {
//   HomeScanModelSheetWidget({required this.heading, super.key});
//   String heading;
//
//   @override
//   ConsumerState<HomeScanModelSheetWidget> createState() =>
//       _HomesScanModelSheetWidgetState();
// }
//
// class _HomesScanModelSheetWidgetState
//     extends ConsumerState<HomeScanModelSheetWidget> {
//   int currentStep = 1;
//   final ScrollController _scrollController = ScrollController();
//
//   final List<String> houseTypes = [
//     "Veg only",
//     "Non-veg only",
//     "Jain",
//     "Half Jain (No onion / No garlic) "
//   ];
//   final List<String> furnishedOptions = ["Party (Any)", "Guests visit","Pooja","Celebration","Corporate","Others"];
//   final List<String> roomOptions = [
//  "Breakfast",
//     "Lunch",
//     "Evening Snacks / Hi-tea",
//     "Dinner"
//   ];
//
//   final List<String> homeSqOptions = [
//     "North Indian",
//     "Chinese",
//     "Italian",
//     "American",
//     "Continental",
//     "Thai"
//   ];
//
//   final List<Map<String, dynamic>> sizeOptions = [
//     {
//       "title": "Small",
//       "description": "Under 500 sq. ft.",
//       "price": 1000,
//       "originalPrice": 1200
//     },
//     {
//       "title": "Medium",
//       "description": "Under 1500 sq. ft.",
//       "price": 1000,
//       "originalPrice": 1200
//     },
//     {
//       "title": "Big",
//       "description": "Under 3000 sq. ft.",
//       "price": 1000,
//       "originalPrice": 1200
//     },
//     {
//       "title": "Large",
//       "description": "Under 5000 sq. ft.",
//       "price": 1000,
//       "originalPrice": 1200
//     },
//   ];
//   final List<Map<String, dynamic>> services = [
//     {"service": "Vacuuming service", "price": 150, "originalPrice": 120},
//     {"service": "Window cleaning", "price": 150, "originalPrice": 120},
//     {"service": "Fridge cleaning", "price": 150, "originalPrice": 120},
//     {"service": "Shampooing service", "price": 150, "originalPrice": 120},
//     {"service": "Washroom cleaning", "price": 150, "originalPrice": 120},
//     {"service": "Kitchen cleaning", "price": 150, "originalPrice": 120}
//   ];
//
//   void nextStep() {
//     if (currentStep < 6) {
//       setState(() {
//         currentStep++;
//       });
//       _scrollController.animateTo(
//         _scrollController.offset + 100,
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.easeInOut,
//       );
//     }
//   }
//
//   void previousStep() {
//     if (currentStep > 1) {
//       setState(() {
//         currentStep--;
//       });
//       _scrollController.animateTo(
//         _scrollController.offset - 100,
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.easeInOut,
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final taskData = ref.watch(addTaskProvider);
//     return SizedBox(
//       height:
//           currentStep == 6 ? MediaQuery.of(context).size.height * 0.85 : null,
//       child: Stack(
//         children: [
//           SingleChildScrollView(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Rock-My-Party Catering Service",style: appTextTheme.titleMedium?.copyWith(color: AppColors.secondary),
//                   ),
//                   verticalSpaceRegular,
//                   Text("Get a free consultation",
//                       style: appTextTheme.titleMedium
//                           ?.copyWith(color: AppColors.primary)),
//                   verticalSpaceRegular,
//                   Text("""Get expert guidance and suggestions to make your event
// one-of-a-kind. Our team will understand your requirements, curate the perfect menu, and suggest the best approach to create an unforgettable experience!""",
//                   style: appTextTheme.displaySmall?.copyWith(color: AppColors.secondary),),
//                   verticalSpaceMoreThanRegular,
//                   Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(10),
//                       color: const Color(0xffF2F2F2),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         if (currentStep == 1)
//                           _buildSelection("Select your food preference", houseTypes,
//                               (value) {
//                             ref.read(addTaskProvider.notifier).state =
//                                 taskData.copyWith(houseType: value);
//                             nextStep();
//                           }),
//                         if (currentStep == 2)
//                           _buildSelection(
//                               "Let us know what event you're planning?", furnishedOptions,
//                               (value) {
//                             ref.read(addTaskProvider.notifier).state =
//                                 taskData.copyWith(yourSpace: value);
//                             nextStep();
//                           }),
//                         if (currentStep == 3)
//                           _buildSelection("Select meal type", roomOptions,
//                               (value) {
//                             ref.read(addTaskProvider.notifier).state =
//                                 taskData.copyWith(rooms: value);
//                             nextStep();
//                           }),
//                         if (currentStep == 4)
//                           _buildSelection(
//                               "Select cuisine", homeSqOptions,
//                               (value) {
//                             ref.read(addTaskProvider.notifier).state =
//                                 taskData.copyWith(homeSq: value);
//                             nextStep();
//                           }),
//                         if (currentStep == 5)
//                           _buildSelection("Tell us more", sizeOptions, (value) {
//                             ref.read(addTaskProvider.notifier).state =
//                                 taskData.copyWith(sqSize: value);
//                             nextStep();
//                           }),
//                         if (currentStep == 6)
//                           _buildSelection(
//                               "Optional add-ons \nto enhance your task",
//                               services, (selectedService) {
//                             final updatedServices =
//                                 List<String>.from(taskData.services ?? []);
//
//                             if (updatedServices.contains(selectedService)) {
//                               updatedServices.remove(selectedService);
//                             } else {
//                               updatedServices.add(selectedService);
//                             }
//
//                             ref.read(addTaskProvider.notifier).state =
//                                 taskData.copyWith(services: updatedServices);
//                           }),
//                       ],
//                     ),
//                   ),
//                   verticalSpaceMoreThanRegular,
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       if (currentStep > 1)
//                         IconButton(
//                           icon: const Icon(Icons.keyboard_arrow_left,
//                               size: 28, color: Colors.black54),
//                           onPressed: previousStep,
//                         ),
//                       Expanded(
//                         child: SingleChildScrollView(
//                           controller: _scrollController,
//                           scrollDirection: Axis.horizontal,
//                           child: Row(
//                             children: List.generate(6, (index) {
//                               bool isActive = index + 1 <= currentStep;
//                               return Row(
//                                 children: [
//                                   Icon(
//                                     Icons.radio_button_checked,
//                                     size: 16,
//                                     color: isActive
//                                         ? Colors.orange
//                                         : const Color(0xffEBEBEB),
//                                   ),
//                                   if (index != 5)
//                                     Container(
//                                       margin: const EdgeInsets.symmetric(
//                                           horizontal: 4),
//                                       width: 40,
//                                       height: 2,
//                                       color: const Color(0xffD9D9D9),
//                                     ),
//                                 ],
//                               );
//                             }),
//                           ),
//                         ),
//                       ),
//                       if (currentStep < 6 && currentStep > 1)
//                         IconButton(
//                           icon: const Icon(Icons.keyboard_arrow_right,
//                               size: 28, color: Colors.black54),
//                           onPressed: nextStep,
//                         ),
//                     ],
//                   ),
//                   (currentStep == 6)
//                       ? verticalSpaceRegular
//                       : const SizedBox.shrink()
//                 ],
//               ),
//             ),
//           ),
//           if (currentStep == 6)
//             Align(
//               alignment: Alignment.bottomCenter,
//               child: SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: () {
//                     print("Task Completed: ${taskData.toJson()}");
//                     ref.invalidate(addTaskProvider);
//                     Navigator.pop(context);
//                     showModalBottomSheet(
//                       context: context,
//                       isScrollControlled: true,
//                       backgroundColor: Colors.transparent,
//                       builder: (context) => CommonBottomSheet(
//                         child: HomeScanProModelSheetWidget(
//                           heading: "Home scan pro",
//                         ),
//                         //Express Cleaning
//                       ),
//                     );
//                   },
//                   child: Text("Add task",
//                       style: appTextTheme.bodyMedium
//                           ?.copyWith(color: Colors.white)),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSelection(
//       String title, List<dynamic> options, Function(String) onSelect) {
//     final taskData = ref.watch(addTaskProvider);
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(title, style: appTextTheme.titleMedium),
//         if (currentStep == 6) ...[
//           verticalSpaceSmall,
//           Text(
//             "Prebook and save 25%",
//             style:
//                 appTextTheme.bodyMedium?.copyWith(color: AppColors.secondary),
//           )
//         ],
//         verticalSpaceRegular,
//         ...options.map((option) {
//           final bool isSizeOption =
//               option is Map<String, dynamic> && option.containsKey('title');
//           final bool isServiceOption =
//               option is Map<String, dynamic> && option.containsKey('service');
//           final bool isHomeSqOption =
//               option is Map<String, dynamic> && option.containsKey('size');
//           final String displayText = isServiceOption
//               ? option['service']
//               : isSizeOption
//                   ? option['title']
//                   : isHomeSqOption
//                       ? option['size']
//                       : option;
//
//           bool isSelected = false;
//           switch (currentStep) {
//             case 1:
//               isSelected = taskData.houseType == displayText;
//               break;
//             case 2:
//               isSelected = taskData.yourSpace == displayText;
//               break;
//             case 3:
//               isSelected = taskData.rooms == displayText;
//               break;
//             case 4:
//               isSelected = taskData.homeSq == displayText;
//               break;
//             case 5:
//               isSelected = taskData.sqSize == displayText;
//               break;
//             case 6:
//               isSelected = taskData.services == displayText;
//               break;
//           }
//
//           return GestureDetector(
//             onTap: isServiceOption
//                 ? null
//                 : () {
//                     switch (currentStep) {
//                       case 1:
//                         ref.read(addTaskProvider.notifier).state =
//                             taskData.copyWith(houseType: displayText);
//                         break;
//                       case 2:
//                         ref.read(addTaskProvider.notifier).state =
//                             taskData.copyWith(yourSpace: displayText);
//                         break;
//                       case 3:
//                         ref.read(addTaskProvider.notifier).state =
//                             taskData.copyWith(rooms: displayText);
//                         break;
//                       case 4:
//                         ref.read(addTaskProvider.notifier).state =
//                             taskData.copyWith(homeSq: displayText);
//                         break;
//                       case 5:
//                         ref.read(addTaskProvider.notifier).state =
//                             taskData.copyWith(sqSize: displayText);
//                         break;
//                     }
//                     onSelect(displayText);
//                   },
//             child: Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(16),
//               margin: const EdgeInsets.only(bottom: 8),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(8),
//                 color: isServiceOption
//                     ? Colors.white
//                     : isSelected
//                         ? AppColors.secondary
//                         : Colors.white,
//                 border: Border.all(color: const Color(0xffCACACA)),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         displayText,
//                         style: appTextTheme.titleSmall?.copyWith(
//                           color: isServiceOption
//                               ? AppColors.primary
//                               : isSelected
//                                   ? Colors.white
//                                   : AppColors.primary,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       if (isServiceOption)
//                         Row(
//                           children: [
//                             Text(
//                               '₹${option['originalPrice']}',
//                               style: appTextTheme.titleSmall?.copyWith(
//                                 decoration: TextDecoration.lineThrough,
//                                 color: isServiceOption
//                                     ? AppColors.secondary
//                                     : isSelected
//                                         ? Colors.white.withOpacity(.6)
//                                         : AppColors.secondary,
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             Text(
//                               '₹${option['price']}',
//                               style: appTextTheme.titleSmall?.copyWith(
//                                 color: isServiceOption
//                                     ? AppColors.primary
//                                     : isSelected
//                                         ? Colors.white
//                                         : AppColors.primary,
//                               ),
//                             ),
//                           ],
//                         ),
//                       if (isSizeOption)
//                         Text(
//                           option['description'],
//                           style: appTextTheme.bodySmall?.copyWith(
//                             color: isSelected
//                                 ? Colors.white.withOpacity(.6)
//                                 : AppColors.secondary,
//                           ),
//                         ),
//                     ],
//                   ),
//                   if (isServiceOption)
//                     GestureDetector(
//                       onTap: () {
//                         final currentServices =
//                             List<String>.from(taskData.services ?? []);
//                         if (currentServices.contains(displayText)) {
//                           currentServices.remove(displayText);
//                         } else {
//                           currentServices.add(displayText);
//                         }
//                         ref.read(addTaskProvider.notifier).state =
//                             taskData.copyWith(services: currentServices);
//                       },
//                       child: Container(
//                         width: 97.sp,
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(10),
//                           color: (taskData.services ?? []).contains(displayText)
//                               ? const Color(0xffEBEBEB)
//                               : AppColors.secondary,
//                         ),
//                         child: Center(
//                           child: Text(
//                             (taskData.services ?? []).contains(displayText)
//                                 ? "Added"
//                                 : 'Add to task',
//                             style: appTextTheme.titleSmall?.copyWith(
//                               color: (taskData.services ?? [])
//                                       .contains(displayText)
//                                   ? AppColors.secondary
//                                   : Colors.white,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   if (isSizeOption || isHomeSqOption)
//                     Row(
//                       children: [
//                         Text(
//                           '₹${option['originalPrice']}',
//                           style: appTextTheme.titleSmall?.copyWith(
//                             decoration: TextDecoration.lineThrough,
//                             color: isSelected
//                                 ? Colors.white.withOpacity(.6)
//                                 : AppColors.secondary,
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Text(
//                           '₹${option['price']}',
//                           style: appTextTheme.titleSmall?.copyWith(
//                             color:
//                                 isSelected ? Colors.white : AppColors.primary,
//                           ),
//                         ),
//                       ],
//                     ),
//                 ],
//               ),
//             ),
//           );
//         }),
//       ],
//     );
//   }
// }
