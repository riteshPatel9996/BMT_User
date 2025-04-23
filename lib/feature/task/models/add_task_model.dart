class AddTaskModel {
  String? houseType;
  String? yourSpace;
  String? rooms;
  String? homeSq;
  String? sqSize;
  List<String>? services;


  AddTaskModel(
      {
        this.houseType,
        this.yourSpace,
        this.rooms,
        this.homeSq,
        this.sqSize,
       this.services
      });

  AddTaskModel.fromJson(Map<String, dynamic> json) {
    houseType = json['house_type'];
    yourSpace = json['your_space'];
    rooms = json['rooms'];
    homeSq = json['home_sq'];
    sqSize = json['sq_size'];
    services = List<String>.from(json['services'] ?? []);

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['house_type'] = houseType;
    data['your_space'] = yourSpace;
    data['rooms'] = rooms;
    data['home_sq'] = homeSq;
    data['sq_size'] = sqSize;
    data['services'] = services;
    return data;
  }

  AddTaskModel copyWith({
    String? houseType,
    String? yourSpace,
    String? rooms,
    String? homeSq,
    String? sqSize,
    List<String>? services,

  }) {
    return AddTaskModel(
      houseType: houseType ?? this.houseType,
      yourSpace: yourSpace ?? this.yourSpace,
      rooms: rooms ?? this.rooms,
      homeSq: homeSq ?? this.homeSq,
      sqSize: sqSize ?? this.sqSize,
      services: services ?? this.services,
    );
  }
}