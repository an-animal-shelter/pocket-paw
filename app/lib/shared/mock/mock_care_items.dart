// TEMP mock data — replaced by the admin panel later.
import '../models/care_item.dart';
import 'mock_photos.dart';

abstract final class MockCareItems {
  static const dinner = CareItem(
    id: 'dinner',
    title: 'bowl of dinner',
    effectLabel: 'fills hunger +40%',
    priceUsd: 5,
    icon: MockPhotos.dinner,
    stat: CareStat.hunger,
    boost: 40,
    actionTitle: 'send dinner to {name}',
    sendingTitle: 'sending dinner to {name}',
    purpose: '{name}\'s evening meal',
    sentTitle: 'yay! {name}\'s dinner is on the way',
    sentSubtitle: 'our volunteers will snap a photo once the bowl is full.',
  );

  static const vitamins = CareItem(
    id: 'vitamins',
    title: 'daily vitamins',
    effectLabel: 'boosts health +30%',
    priceUsd: 10,
    icon: MockPhotos.vitamins,
    stat: CareStat.health,
    boost: 30,
    actionTitle: 'send vitamins to {name}',
    sendingTitle: 'sending vitamins to {name}',
    purpose: '{name}\'s daily vitamins',
    sentTitle: 'yay! {name}\'s vitamins are on the way',
    sentSubtitle: 'our volunteers will snap a photo after the morning dose.',
  );

  static const vetCheckup = CareItem(
    id: 'vet_checkup',
    title: 'vet checkup',
    effectLabel: 'boosts health +50%',
    priceUsd: 25,
    icon: MockPhotos.vet,
    stat: CareStat.health,
    boost: 50,
    fullIfAtLeastHalf: true,
    actionTitle: 'book a vet checkup for {name}',
    sendingTitle: 'booking a vet checkup for {name}',
    purpose: '{name}\'s vet visit',
    sentTitle: 'yay! {name}\'s vet checkup is booked',
    sentSubtitle: 'our volunteers will share the vet\'s notes and a photo.',
  );

  static const squeakyToy = CareItem(
    id: 'squeaky_toy',
    title: 'squeaky toy',
    effectLabel: 'lifts mood +50%',
    priceUsd: 8,
    icon: MockPhotos.toy,
    stat: CareStat.mood,
    boost: 50,
    actionTitle: 'send a squeaky toy to {name}',
    sendingTitle: 'sending a squeaky toy to {name}',
    purpose: '{name}\'s new toy',
    sentTitle: 'yay! {name}\'s new toy is on the way',
    sentSubtitle: 'our volunteers will snap a photo of the first squeak.',
  );

  static const all = [dinner, vitamins, vetCheckup, squeakyToy];
}
