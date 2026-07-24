import 'package:flutter/material.dart';

/// A single service category, shared verbatim by every module.
class EventCategory {
  const EventCategory({
    required this.label,
    required this.icon,
    this.isVenueLike = false,
  });

  /// The canonical, human-readable label. This exact string is what gets
  /// stored on a [Business], filtered on by the customer, and listed in the
  /// admin category manager — there is only ever one spelling per category.
  final String label;

  final IconData icon;

  /// Venue-like categories are the ones where guest capacity and parking
  /// actually matter: they are scored on those in the vendor Quality Score
  /// and expose the capacity filter to customers.
  final bool isVenueLike;
}

/// The single source of truth for service categories across the entire app.
///
/// The customer browse rail, the vendor registration dropdown and the admin
/// category manager all read from this one list, so a vendor who registers
/// under "Halls" is always findable under the customer "Halls" filter. Before
/// this list existed the three modules each had their own divergent taxonomy
/// and a vendor could register into a category no customer filter could reach.
const List<EventCategory> kEventCategories = [
  EventCategory(label: 'Halls', icon: Icons.domain_rounded, isVenueLike: true),
  EventCategory(label: 'Catering', icon: Icons.restaurant_rounded, isVenueLike: true),
  EventCategory(label: 'Photography', icon: Icons.photo_camera_rounded),
  EventCategory(label: 'Makeup', icon: Icons.face_retouching_natural_rounded),
  EventCategory(label: 'Salon', icon: Icons.content_cut_rounded),
  EventCategory(label: 'Music', icon: Icons.music_note_rounded),
  EventCategory(label: 'Decor', icon: Icons.local_florist_rounded, isVenueLike: true),
  EventCategory(label: 'Bakery', icon: Icons.cake_rounded),
  EventCategory(label: 'Planning', icon: Icons.event_note_rounded),
  EventCategory(label: 'Other', icon: Icons.storefront_rounded),
];

/// Just the labels, in display order — handy for dropdowns and validation.
List<String> get kEventCategoryLabels =>
    [for (final category in kEventCategories) category.label];

/// The venue-like category labels, derived from [kEventCategories] so the
/// Quality Score's capacity/parking logic can never drift from the taxonomy.
final Set<String> kVenueLikeCategories = {
  for (final category in kEventCategories)
    if (category.isVenueLike) category.label,
};

EventCategory? eventCategoryByLabel(String label) {
  for (final category in kEventCategories) {
    if (category.label == label) return category;
  }
  return null;
}

IconData eventCategoryIcon(String label) =>
    eventCategoryByLabel(label)?.icon ?? Icons.storefront_rounded;
