import 'package:flutter_test/flutter_test.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'package:ku_shared_services/ku_shared_services.dart';

void main() {
  group('KuSessionState Role Guard (RBAC)', () {
    test('customer cannot access merchant or admin portals', () {
      const state = KuSessionState(
        isInitializing: false,
        user: KuUser(
          uid: 'u1',
          fullName: 'Ali',
          email: 'ali@iq.test',
          phone: '+9647701112222',
          role: KuUserRole.customer,
        ),
      );
      expect(state.hasAnyRole({KuUserRole.customer}), isTrue);
      expect(state.hasAnyRole({KuUserRole.merchant}), isFalse);
      expect(state.hasAnyRole({KuUserRole.admin, KuUserRole.superAdmin}), isFalse);
    });

    test('suspended accounts are always denied access even with admin role', () {
      const state = KuSessionState(
        isInitializing: false,
        user: KuUser(
          uid: 'u2',
          fullName: 'Suspended Admin',
          email: 'admin@kushop.iq',
          phone: '+9647700000000',
          role: KuUserRole.admin,
          status: 'suspended',
        ),
      );
      expect(state.hasAnyRole({KuUserRole.admin, KuUserRole.superAdmin}), isFalse);
    });

    test('super_admin passes admin guard cleanly', () {
      const state = KuSessionState(
        isInitializing: false,
        user: KuUser(
          uid: 'u3',
          fullName: 'Root Admin',
          email: 'root@kushop.iq',
          phone: '+9647709999999',
          role: KuUserRole.superAdmin,
          status: 'active',
        ),
      );
      expect(state.hasAnyRole({KuUserRole.admin, KuUserRole.superAdmin}), isTrue);
    });
  });
}
