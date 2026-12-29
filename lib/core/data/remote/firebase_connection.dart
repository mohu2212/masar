import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

/// A signed-in user and the database as that user sees it.
typedef FirebaseSession = ({FirebaseDatabase database, String userId});

/// One user's own way into Firebase.
///
/// The rider and the simulated captain are two users on one phone. Each gets a
/// named app, and with it a separate account and a separate connection: that
/// is what keeps the captain online while the rider is cut off.
class FirebaseConnection {
  FirebaseConnection({required this._name, required this._options});

  final String _name;
  final FirebaseOptions _options;

  Future<FirebaseSession>? _session;

  /// Signs in without a form on the first call, and reuses it afterwards. A
  /// failed attempt is forgotten, so a retry really tries again.
  Future<FirebaseSession> open() {
    return _session ??= _open().onError<Object>((error, stackTrace) {
      _session = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  Future<FirebaseSession> _open() async {
    final app = await Firebase.initializeApp(name: _name, options: _options);
    final auth = FirebaseAuth.instanceFor(app: app);
    final user = auth.currentUser ?? (await auth.signInAnonymously()).user;
    if (user == null) {
      throw FirebaseException(plugin: 'firebase_auth', code: 'no-user');
    }
    return (database: FirebaseDatabase.instanceFor(app: app), userId: user.uid);
  }
}
