// TEMP mock data — replaced by the admin panel later.
// Everything user-facing is lowercase.
import '../models/buddy.dart';
import 'mock_photos.dart';

abstract final class MockBuddies {
  static const greenHills = 'green hills shelter';
  static const sunnyside = 'sunnyside paws';

  static const milo = Buddy(
    id: 'milo',
    name: 'milo',
    ageYears: 2,
    species: Species.dog,
    breed: 'mixed breed dog',
    shelterName: greenHills,
    status: BuddyStatus.hungry,
    description: 'gentle soul who loves morning walks and crunchy treats. '
        'currently waiting for his evening bowl.',
    photo: MockPhotos.milo,
    hunger: 35,
    health: 85,
    mood: 70,
  );

  static const luna = Buddy(
    id: 'luna',
    name: 'luna',
    ageYears: 1,
    species: Species.cat,
    breed: 'tabby cat',
    shelterName: greenHills,
    status: BuddyStatus.needsMeds,
    description: 'curious little purr machine recovering from a mild cold. '
        'needs daily immune drops.',
    photo: MockPhotos.luna,
    hunger: 80,
    health: 45,
    mood: 60,
  );

  static const archie = Buddy(
    id: 'archie',
    name: 'archie',
    ageYears: 4,
    species: Species.dog,
    breed: 'beagle mix',
    shelterName: sunnyside,
    status: BuddyStatus.playful,
    description: 'tail never stops wagging, even on rainy days. '
        'dreaming of a new rope toy to chew.',
    photo: MockPhotos.archie,
    hunger: 75,
    health: 90,
    mood: 40,
  );

  static const cleo = Buddy(
    id: 'cleo',
    name: 'cleo',
    ageYears: 3,
    species: Species.cat,
    breed: 'calico cat',
    shelterName: sunnyside,
    status: BuddyStatus.hungry,
    description: 'queen of sunny windowsills. polite, calm, '
        'and always on time for wet food.',
    photo: MockPhotos.cleo,
    hunger: 30,
    health: 95,
    mood: 80,
  );

  static const bruno = Buddy(
    id: 'bruno',
    name: 'bruno',
    ageYears: 5,
    species: Species.dog,
    breed: 'labrador mix',
    shelterName: greenHills,
    status: BuddyStatus.needsCheckup,
    description: 'big friendly bear who greets everyone at the gate. '
        'due for his monthly joint vitamins.',
    photo: MockPhotos.bruno,
    hunger: 70,
    health: 50,
    mood: 85,
  );

  static const all = [milo, luna, archie, cleo, bruno];

  static Buddy byId(String id) => all.firstWhere((b) => b.id == id);
}
