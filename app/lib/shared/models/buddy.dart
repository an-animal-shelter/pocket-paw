/// A shelter animal the user can care for.
///
/// Stats are whole percents, always within 0–100.
class Buddy {
  const Buddy({
    required this.id,
    required this.name,
    required this.ageYears,
    required this.species,
    required this.breed,
    required this.shelterName,
    required this.status,
    required this.description,
    required this.photo,
    required this.hunger,
    required this.health,
    required this.mood,
  })  : assert(hunger >= 0 && hunger <= 100),
        assert(health >= 0 && health <= 100),
        assert(mood >= 0 && mood <= 100);

  final String id;
  final String name;
  final int ageYears;
  final Species species;

  /// Full line used on the profile, e.g. "mixed breed dog".
  final String breed;

  /// Lowercase, e.g. "green hills shelter".
  final String shelterName;
  final BuddyStatus status;
  final String description;

  /// Asset path for now; becomes a storage URL once the admin panel exists.
  final String photo;

  final int hunger;
  final int health;
  final int mood;

  /// "2 yrs" / "1 yr"
  String get ageLabel => ageYears == 1 ? '1 yr' : '$ageYears yrs';

  /// "urgent care" filter: hunger or health below 50%.
  bool get needsUrgentCare => hunger < 50 || health < 50;

  Buddy copyWith({int? hunger, int? health, int? mood}) => Buddy(
        id: id,
        name: name,
        ageYears: ageYears,
        species: species,
        breed: breed,
        shelterName: shelterName,
        status: status,
        description: description,
        photo: photo,
        hunger: hunger ?? this.hunger,
        health: health ?? this.health,
        mood: mood ?? this.mood,
      );
}

enum Species {
  dog('dog'),
  cat('cat');

  const Species(this.label);
  final String label;
}

/// Badge on the buddy card, set by the shelter.
enum BuddyStatus {
  hungry('hungry'),
  needsMeds('needs meds'),
  needsCheckup('needs checkup'),
  playful('feeling playful');

  const BuddyStatus(this.label);
  final String label;
}
