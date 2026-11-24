import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';

void main() {
  test('a draft compares its text and never prints it', () {
    const draft = ClientProfileDraft(name: 'Ana', phone: '(43) 99999-8888');
    const same = ClientProfileDraft(name: 'Ana', phone: '(43) 99999-8888');

    expect(draft, same);
    expect(draft.hashCode, same.hashCode);
    expect(draft, isNot(ClientProfileDraft.empty));
    expect(ClientProfileDraft.empty.name, isEmpty);
    expect(ClientProfileDraft.empty.phone, isEmpty);
    expect(draft.toString(), isNot(contains('Ana')));
  });
}
