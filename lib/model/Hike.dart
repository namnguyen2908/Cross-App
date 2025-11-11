class Hike {
  int? hikeId;
  String name;
  String location;
  DateTime date;
  String parking;
  double length;
  String difficulty;
  String description;
  String? weatherForecast;
  double? altitude;

  Hike({
    this.hikeId,
    required this.name,
    required this.location,
    required this.date,
    required this.parking,
    required this.length,
    required this.difficulty,
    required this.description,
    this.weatherForecast,
    this.altitude,
  });

  Map<String, dynamic> toMap() {
    return {
      'hikeId': hikeId,
      'name': name,
      'location': location,
      'date': date.toIso8601String(),
      'parking': parking,
      'length': length,
      'difficulty': difficulty,
      'description': description,
      'weatherForecast': weatherForecast,
      'altitude': altitude,
    };
  }

  factory Hike.fromMap(Map<String, dynamic> map) {
    return Hike(
      hikeId: map['hikeId'],
      name: map['name'],
      location: map['location'],
      date: DateTime.parse(map['date']),
      parking: map['parking'],
      length: map['length'],
      difficulty: map['difficulty'],
      description: map['description'],
      weatherForecast: map['weatherForecast'],
      altitude: map['altitude'],
    );
  }

  Hike copyWith({
    int? hikeId,
    String? name,
    String? location,
    DateTime? date,
    String? parking,
    double? length,
    String? difficulty,
    String? description,
    String? weatherForecast,
    double? altitude,
  }) {
    return Hike(
      hikeId: hikeId ?? this.hikeId,
      name: name ?? this.name,
      location: location ?? this.location,
      date: date ?? this.date,
      parking: parking ?? this.parking,
      length: length ?? this.length,
      difficulty: difficulty ?? this.difficulty,
      description: description ?? this.description,
      weatherForecast: weatherForecast ?? this.weatherForecast,
      altitude: altitude ?? this.altitude,
    );
  }

  @override
  String toString() {
    return 'Hike(hikeId: $hikeId, name: $name, location: $location, difficulty: $difficulty, length: $length, date: $date, parking: $parking, description: $description, weatherForecast: $weatherForecast, altitude: $altitude)';
  }
}