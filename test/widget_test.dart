import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_party/main.dart';
import 'package:flutter_party/user/models/marketplace_vendor.dart';
import 'package:flutter_party/user/services/security_api_service.dart';
import 'package:flutter_party/user/providers/security_provider.dart';
import 'package:flutter_party/user/services/user_profile_api_service.dart';
import 'package:flutter_party/user/providers/user_profile_provider.dart';
import 'package:flutter_party/user/services/chat_api_service.dart';
import 'package:flutter_party/user/providers/chat_provider.dart';
import 'package:flutter_party/user/services/checklist_api_service.dart';
import 'package:flutter_party/user/providers/checklist_provider.dart';
import 'package:flutter_party/user/providers/event_provider.dart';
import 'package:flutter_party/user/providers/vendor_marketplace_provider.dart';
import 'package:flutter_party/user/services/wishlist_api_service.dart';
import 'package:flutter_party/user/providers/wishlist_provider.dart';
import 'package:flutter_party/user/services/event_api_service.dart';
import 'package:flutter_party/user/services/vendor_api_service.dart';

void main() {
  testWidgets('EventFlow home screen renders', (WidgetTester tester) async {
    final fakeEventApiService = _FakeEventApiService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Start with no events so the home hero shows the empty "start
          // planning" state; the test then creates one through the flow and
          // asserts the active-event hero. (Removing the demo seed keeps the
          // derived activeEventProvider null until an event is added.)
          eventsProvider
              .overrideWith((ref) => EventsNotifier()..removeEvent('evt_seed_wedding')),
          vendorApiServiceProvider.overrideWithValue(_FakeVendorApiService()),
          eventApiServiceProvider.overrideWithValue(fakeEventApiService),
          chatApiServiceProvider.overrideWithValue(_FakeChatApiService()),
          securityApiServiceProvider.overrideWithValue(
            _FakeSecurityApiService(),
          ),
          userProfileApiServiceProvider.overrideWithValue(
            _FakeUserProfileApiService(),
          ),
          checklistApiServiceProvider.overrideWithValue(
            _FakeChecklistApiService(),
          ),
          wishlistApiServiceProvider.overrideWithValue(
            _FakeWishlistApiService(),
          ),
        ],
        child: const EventFlowApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Log In'), findsOneWidget);
    await tester.ensureVisible(find.text('Log In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    expect(find.text('Hafla'), findsOneWidget);
    expect(find.text('Your Dream Event Starts Here'), findsOneWidget);
    expect(find.text('Browse Categories'), findsOneWidget);
    expect(find.text('Nearby Vendors'), findsOneWidget);
    expect(find.text('The Evergreen Pavilion'), findsOneWidget);
    expect(find.text('Petal & Brush Artistry'), findsOneWidget);

    await tester.tap(find.text('Start Planning Your Event'));
    await tester.pumpAndSettle();

    expect(find.text('Plan your event'), findsOneWidget);
    expect(find.text('Wedding'), findsOneWidget);

    await tester.enterText(
      find.byType(EditableText).first,
      'Smith & Co. Wedding',
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'San Francisco, CA');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -420));
    await tester.pumpAndSettle();

    expect(find.text('Get started'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(fakeEventApiService.createdEvent?.eventType, 'Wedding');
    expect(fakeEventApiService.createdEvent?.eventName, 'Smith & Co. Wedding');
    expect(fakeEventApiService.createdEvent?.location, 'San Francisco, CA');
    expect(fakeEventApiService.createdEvent?.eventDate, isNotNull);
    expect(find.textContaining('days left'), findsOneWidget);
    expect(find.text('View Checklist'), findsOneWidget);
    expect(find.text('Create Wishlist'), findsOneWidget);
    expect(find.text('Add Event'), findsOneWidget);

    // Open the checklist for the created event. The checklist is shared demo
    // data (6 tasks, 4 done), so it renders the seeded milestone and tasks.
    await tester.tap(find.text('View Checklist'));
    await tester.pumpAndSettle();

    expect(find.text('Smith & Co. Wedding'), findsOneWidget);
    expect(find.text('YOUR CHECKLIST'), findsOneWidget);
    expect(find.text('4 of 6 done'), findsOneWidget);
    // Pending tasks are grouped by category; 'Order the cake' is under FOOD.
    expect(find.text('Order the cake'), findsOneWidget);
  });
}

class _FakeVendorApiService extends VendorApiService {
  @override
  Future<PaginatedVendors> getVendors({
    required int page,
    int limit = 10,
    String? location,
    String? currencyCode,
  }) async {
    return const PaginatedVendors(
      vendors: [
        MarketplaceVendor(
          id: 'vendor_1',
          name: 'The Evergreen Pavilion',
          rating: 4.9,
          priceLevel: '\$\$\$',
          description:
              'Premium banquet hall with forest-themed decor and full catering services.',
          imageUrl: '',
          phone: '',
          whatsapp: '',
        ),
        MarketplaceVendor(
          id: 'vendor_2',
          name: 'Petal & Brush Artistry',
          rating: 4.7,
          priceLevel: '\$\$',
          description:
              'Expert bridal makeup and hair styling for a timeless, natural look.',
          imageUrl: '',
          phone: '',
          whatsapp: '',
        ),
      ],
      page: 1,
      limit: 10,
      hasNextPage: false,
    );
  }
}

class _FakeEventApiService extends EventApiService {
  CreateEventRequest? createdEvent;

  @override
  Future<void> createEvent(CreateEventRequest event) async {
    createdEvent = event;
  }
}

class _FakeChatApiService extends ChatApiService {
  String? lastMessage;

  @override
  Future<ChatReply> sendMessage(String message) async {
    lastMessage = message;
    return ChatReply(message: 'AI reply for: $message');
  }
}

class _FakeSecurityApiService extends SecurityApiService {
  UpdatePasswordRequest? passwordRequest;
  bool? authenticatorEnabled;
  bool? smsEnabled;
  String? revokedSessionId;
  var revokedAllSessions = false;

  @override
  Future<void> updatePassword(UpdatePasswordRequest request) async {
    passwordRequest = request;
  }

  @override
  Future<void> updateTwoFactor({
    required bool authenticatorEnabled,
    required bool smsEnabled,
  }) async {
    this.authenticatorEnabled = authenticatorEnabled;
    this.smsEnabled = smsEnabled;
  }

  @override
  Future<void> revokeSessions({String? sessionId}) async {
    revokedSessionId = sessionId;
    revokedAllSessions = sessionId == null;
  }
}

class _FakeUserProfileApiService extends UserProfileApiService {
  UserProfile? updatedProfile;

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    updatedProfile = profile;
    return profile;
  }
}

class _FakeChecklistApiService extends ChecklistApiService {
  CreateChecklistTaskRequest? createdTask;
  var _nextId = 0;

  @override
  Future<ChecklistTask> createTask(CreateChecklistTaskRequest task) async {
    createdTask = task;
    _nextId += 1;
    return ChecklistTask(
      id: 'task_$_nextId',
      name: task.name,
      dueDate: task.dueDate,
    );
  }
}

class _FakeWishlistApiService extends WishlistApiService {
  String? addedUrl;
  SaveWishlistRequest? savedWishlist;

  @override
  Future<WishlistItem> addItemByUrl(String url, {String? currencyCode}) async {
    addedUrl = url;
    return WishlistItem(
      url: url,
      title: 'Demo Registry Lamp',
      imageUrl: '',
      price: '\$49',
      sourceDomain: 'etsy.com',
      category: 'HOME DECOR',
    );
  }

  @override
  Future<void> saveWishlist(SaveWishlistRequest wishlist) async {
    savedWishlist = wishlist;
  }
}
