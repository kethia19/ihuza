import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/application_repository.dart';
import '../services/auth_service.dart';
import '../services/chat_repository.dart';
import '../services/notification_repository.dart';
import '../services/opportunity_repository.dart';
import '../services/startup_repository.dart';
import '../services/user_repository.dart';

/// Dependency-injection layer.
///
/// Every repository is exposed as a provider so screens receive their
/// dependencies through Riverpod instead of constructing Firebase objects
/// themselves. In tests we can override these with fakes in one line — that's
/// the scalability/testability argument for this indirection.

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.watch(firebaseAuthProvider)),
);

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(firestoreProvider)),
);

final startupRepositoryProvider = Provider<StartupRepository>(
  (ref) => StartupRepository(ref.watch(firestoreProvider)),
);

final opportunityRepositoryProvider = Provider<OpportunityRepository>(
  (ref) => OpportunityRepository(ref.watch(firestoreProvider)),
);

final applicationRepositoryProvider = Provider<ApplicationRepository>(
  (ref) => ApplicationRepository(ref.watch(firestoreProvider)),
);

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(ref.watch(firestoreProvider)),
);

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(ref.watch(firestoreProvider)),
);
