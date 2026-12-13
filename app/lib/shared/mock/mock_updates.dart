// TEMP mock data — replaced by the admin panel later.
// Captions are written by the shelter, always lowercase.
import '../models/care_update.dart';
import 'mock_buddies.dart';
import 'mock_photos.dart';

abstract final class MockUpdates {
  static List<CareUpdate> get all {
    final now = DateTime.now();
    return [
      CareUpdate(
        id: 'milo-1',
        buddyId: 'milo',
        shelterName: MockBuddies.greenHills,
        caption: 'milo playing with his shelter buddy. '
            'thank you for looking out for him',
        createdAt: now.subtract(const Duration(hours: 2)),
        photo: MockPhotos.miloUpdate,
        reportReceived: true,
      ),
      CareUpdate(
        id: 'cleo-1',
        buddyId: 'cleo',
        shelterName: MockBuddies.sunnyside,
        caption: 'cleo spent the whole morning guarding her windowsill.',
        createdAt: now.subtract(const Duration(hours: 3)),
        photo: MockPhotos.cleoUpdate,
        reportReceived: true,
      ),
      CareUpdate(
        id: 'luna-1',
        buddyId: 'luna',
        shelterName: MockBuddies.greenHills,
        caption: 'luna finished her bowl of dinner and took her immune drops.',
        createdAt: now.subtract(const Duration(hours: 5)),
        photo: MockPhotos.lunaUpdate,
        reportReceived: true,
      ),
      CareUpdate(
        id: 'archie-1',
        buddyId: 'archie',
        shelterName: MockBuddies.sunnyside,
        caption: 'archie\'s bowl is full again. tail is already wagging.',
        createdAt: now.subtract(const Duration(days: 1)),
        photo: MockPhotos.archieUpdate,
        reportReceived: true,
      ),
      CareUpdate(
        id: 'bruno-1',
        buddyId: 'bruno',
        shelterName: MockBuddies.greenHills,
        caption: 'evening bowl served. bruno says thank you with a big wag.',
        createdAt: now.subtract(const Duration(days: 2)),
        photo: MockPhotos.brunoUpdate,
        reportReceived: true,
      ),
    ];
  }
}
