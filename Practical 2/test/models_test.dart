import 'package:flutter_test/flutter_test.dart';
import 'package:disaster_shelter_locator/models/app_user.dart';
import 'package:disaster_shelter_locator/models/shelter.dart';

void main() {
  test('Shelter toMap / fromMap round trip', () {
    final original = Shelter(
      id: 7,
      name: 'Dewan Test',
      address: 'Jalan Test 1',
      type: 'School',
      lat: 3.1,
      lon: 101.7,
      capacity: 100,
      occupied: 40,
      phone: '03-1111 2222',
      isOpen: false,
      facilities: ['Water', 'Food'],
      createdBy: 2,
    );
    final copy = Shelter.fromMap(original.toMap());
    expect(copy.id, 7);
    expect(copy.name, 'Dewan Test');
    expect(copy.isOpen, false);
    expect(copy.facilities, ['Water', 'Food']);
    expect(copy.createdBy, 2);
    expect(copy.available, 60);
  });

  test('new Shelter has no id in its map; empty facilities stay empty', () {
    final s = Shelter(
      name: 'A',
      address: 'B',
      type: 'Other',
      lat: 0,
      lon: 0,
      capacity: 10,
      occupied: 0,
      phone: '1',
      isOpen: true,
      facilities: [],
      createdBy: 1,
    );
    expect(s.toMap().containsKey('id'), false);
    expect(Shelter.fromMap({...s.toMap(), 'id': 1}).facilities, isEmpty);
  });

  test('AppUser toMap / fromMap round trip', () {
    const u = AppUser(
        id: 3,
        name: 'Akma',
        email: 'akma@mail.com',
        role: UserRole.volunteer,
        phone: '012');
    final copy = AppUser.fromMap(u.toMap());
    expect(copy.role, UserRole.volunteer);
    expect(copy.email, 'akma@mail.com');
  });
}
