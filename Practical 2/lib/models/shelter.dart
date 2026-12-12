/// Shelter model. Maps to one row of the `shelters` table.
/// toMap() / fromMap() convert between this object and a database row.
class Shelter {
  final int? id; // null until the database assigns it (AUTOINCREMENT)
  String name;
  String address;
  String type;
  double lat;
  double lon;
  int capacity;
  int occupied;
  String phone;
  bool isOpen;
  List<String> facilities;
  int createdBy; // users.id of the Volunteer who added it (foreign key)

  Shelter({
    this.id,
    required this.name,
    required this.address,
    required this.type,
    required this.lat,
    required this.lon,
    required this.capacity,
    required this.occupied,
    required this.phone,
    required this.isOpen,
    required this.facilities,
    required this.createdBy,
  });

  int get available => (capacity - occupied).clamp(0, capacity);
  double get fill => capacity == 0 ? 1 : occupied / capacity;
  bool get isFull => available == 0;

  /// Object -> database row. `id` is left out when null so SQLite creates it.
  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'address': address,
        'type': type,
        'latitude': lat,
        'longitude': lon,
        'capacity': capacity,
        'occupied': occupied,
        'phone': phone,
        'is_open': isOpen ? 1 : 0, // SQLite has no bool type
        'facilities': facilities.join(','), // stored as "Water,Food,Toilets"
        'created_by': createdBy,
      };

  /// Database row -> object.
  factory Shelter.fromMap(Map<String, Object?> map) {
    final raw = (map['facilities'] as String?) ?? '';
    return Shelter(
      id: map['id'] as int?,
      name: map['name'] as String,
      address: map['address'] as String,
      type: map['type'] as String,
      lat: (map['latitude'] as num).toDouble(),
      lon: (map['longitude'] as num).toDouble(),
      capacity: map['capacity'] as int,
      occupied: map['occupied'] as int,
      phone: map['phone'] as String,
      isOpen: (map['is_open'] as int) == 1,
      facilities: raw.isEmpty ? <String>[] : raw.split(','),
      createdBy: map['created_by'] as int,
    );
  }
}

const List<String> kShelterTypes = [
  'School',
  'Community hall',
  'Mosque / Surau',
  'Stadium',
  'Other',
];

const List<String> kFacilities = [
  'Water',
  'Food',
  'Medical',
  'Toilets',
  'Power',
  'Wheelchair access',
];
