// TEMP mock data — replaced by the admin panel later.
// Files live in lib/shared/mock/images/.
abstract final class MockPhotos {
  static const _dir = 'lib/shared/mock/images';

  // buddies
  static const milo = '$_dir/milo.jpg';
  static const luna = '$_dir/luna.jpg';
  static const archie = '$_dir/archie.jpg';
  static const cleo = '$_dir/cleo.jpg';
  static const bruno = '$_dir/bruno.jpg';

  // updates feed
  static const miloUpdate = '$_dir/milo_update.jpg';
  static const lunaUpdate = '$_dir/luna_update.jpg';
  static const archieUpdate = '$_dir/archie_update.jpg';
  static const cleoUpdate = '$_dir/cleo_update.jpg';
  static const brunoUpdate = '$_dir/bruno_update.jpg';

  // care items (not added yet — the UI falls back to an icon)
  static const dinner = '$_dir/care_dinner.png';
  static const vitamins = '$_dir/care_vitamins.png';
  static const vet = '$_dir/care_vet.png';
  static const toy = '$_dir/care_toy.png';
}
