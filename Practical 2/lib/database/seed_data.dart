import '../models/app_user.dart';

/// First-run data. It is inserted into the database ONCE, when the database
/// file is created (see DatabaseHelper._seed). After that, every screen reads
/// from the database, never from these lists.

/// Volunteer ID codes accepted on the Register screen.
const List<String> kSeedVolunteerCodes = [
  'SH-VOL-2026',
  'SH-VOL-2027',
  'SH-ADM-2026', // codes used in the Practical 1 prototype
  'SH-ADM-2027',
];

/// Demo accounts: [name, email, phone, role, password]
const List<List<Object>> kSeedUsers = [
  ['Demo User', 'user@shelter.com', '012-3456789', UserRole.user, 'user123'],
  [
    'Demo Volunteer',
    'volunteer@shelter.com',
    '013-9876543',
    UserRole.volunteer,
    'volunteer123'
  ],
];

/// Sample shelters (illustrative only). `created_by` is filled in with the
/// demo volunteer's id when they are inserted.
const List<Map<String, Object>> kSeedShelters = [
  {
    'name': 'SK Taman Melati Hall',
    'address': 'Jalan Melati 2, Taman Melati, Kuala Lumpur',
    'type': 'School',
    'latitude': 3.2100,
    'longitude': 101.7270,
    'capacity': 300,
    'occupied': 120,
    'phone': '03-4100 1001',
    'is_open': 1,
    'facilities': 'Water,Food,Toilets,Power',
  },
  {
    'name': 'Dewan Komuniti Setapak',
    'address': 'Jalan Genting Klang, Setapak, Kuala Lumpur',
    'type': 'Community hall',
    'latitude': 3.1990,
    'longitude': 101.7080,
    'capacity': 150,
    'occupied': 140,
    'phone': '03-4022 2002',
    'is_open': 1,
    'facilities': 'Water,Toilets,Medical',
  },
  {
    'name': 'Surau Al-Hidayah',
    'address': 'Lorong Sentul 5, Sentul, Kuala Lumpur',
    'type': 'Mosque / Surau',
    'latitude': 3.1830,
    'longitude': 101.6930,
    'capacity': 80,
    'occupied': 80,
    'phone': '03-4041 3003',
    'is_open': 1,
    'facilities': 'Water,Toilets',
  },
  {
    'name': 'Stadium Titiwangsa Relief Centre',
    'address': 'Jalan Temerloh, Titiwangsa, Kuala Lumpur',
    'type': 'Stadium',
    'latitude': 3.1780,
    'longitude': 101.7050,
    'capacity': 800,
    'occupied': 210,
    'phone': '03-4251 4004',
    'is_open': 1,
    'facilities': 'Water,Food,Medical,Toilets,Power,Wheelchair access',
  },
  {
    'name': 'SMK Bukit Bintang Hall',
    'address': 'Jalan Pudu, Bukit Bintang, Kuala Lumpur',
    'type': 'School',
    'latitude': 3.1480,
    'longitude': 101.7140,
    'capacity': 400,
    'occupied': 0,
    'phone': '03-2145 5005',
    'is_open': 0,
    'facilities': 'Water,Toilets,Power',
  },
  {
    'name': 'Dewan Serbaguna Cheras',
    'address': 'Jalan Cheras, Cheras, Kuala Lumpur',
    'type': 'Community hall',
    'latitude': 3.1070,
    'longitude': 101.7270,
    'capacity': 220,
    'occupied': 60,
    'phone': '03-9100 6006',
    'is_open': 1,
    'facilities': 'Water,Food,Toilets,Wheelchair access',
  },
];
